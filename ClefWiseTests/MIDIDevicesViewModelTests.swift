//
//  MIDIDevicesViewModelTests.swift
//  ClefWiseTests
//

import Foundation
import Testing
@testable import ClefWise

@MainActor
struct MIDIDevicesViewModelTests {
    private static let devices = [
        BluetoothMIDIDevice(id: UUID(), name: "Far", rssi: -90, state: .disconnected),
        BluetoothMIDIDevice(id: UUID(), name: "Piano", rssi: -60, state: .connected),
        BluetoothMIDIDevice(id: UUID(), name: "Near", rssi: -40, state: .disconnected),
        BluetoothMIDIDevice(id: UUID(), name: "Pairing", rssi: -50, state: .connecting),
    ]

    /// A view model observing a mock service, once its availability and device list have arrived.
    private func makeViewModel(
        availability: BluetoothAvailability = .ready,
        devices: [BluetoothMIDIDevice]? = nil
    ) async throws -> (MIDIDevicesViewModel, MockBluetoothMIDIService, Task<Void, Never>) {
        let devices = devices ?? Self.devices
        let service = MockBluetoothMIDIService(availability: availability, devices: devices)
        let viewModel = MIDIDevicesViewModel(bluetoothService: service, inputService: MockMIDIInputService())
        let observation = Task { await viewModel.observe() }
        try await waitUntil {
            viewModel.availability == availability && viewModel.devices.count == devices.count
        }
        return (viewModel, service, observation)
    }

    // MARK: - Devices

    /// Connected and connecting devices come first, each group strongest signal first.
    @Test func splitsConnectedAndNearbyDevices() async throws {
        let (viewModel, _, observation) = try await makeViewModel()
        defer { observation.cancel() }

        #expect(viewModel.connectedDevices.map(\.name) == ["Pairing", "Piano"])
        #expect(viewModel.nearbyDevices.map(\.name) == ["Near", "Far"])
        #expect(viewModel.connectedDevice?.name == "Piano")
    }

    @Test func noConnectedDeviceWhileOnlyConnecting() async throws {
        let pairing = BluetoothMIDIDevice(id: UUID(), name: "Pairing", rssi: -50, state: .connecting)
        let (viewModel, service, observation) = try await makeViewModel(devices: [pairing])
        defer { observation.cancel() }

        #expect(viewModel.connectedDevice == nil)

        service.connect(id: pairing.id)
        try await waitUntil { viewModel.connectedDevice != nil }
        #expect(viewModel.connectedDevice?.name == "Pairing")
    }

    @Test func tappingADisconnectedDeviceConnectsIt() async throws {
        let device = BluetoothMIDIDevice(id: UUID(), name: "Keys", rssi: -50, state: .disconnected)
        let (viewModel, _, observation) = try await makeViewModel(devices: [device])
        defer { observation.cancel() }

        viewModel.didTap(device)

        try await waitUntil { viewModel.devices.first?.state == .connected }
        #expect(viewModel.devices.first?.state == .connected)
    }

    @Test func tappingAConnectedDeviceDisconnectsIt() async throws {
        let device = BluetoothMIDIDevice(id: UUID(), name: "Keys", rssi: -50, state: .connected)
        let (viewModel, _, observation) = try await makeViewModel(devices: [device])
        defer { observation.cancel() }

        viewModel.didTap(device)

        try await waitUntil { viewModel.devices.first?.state == .disconnected }
        #expect(viewModel.devices.first?.state == .disconnected)
        #expect(viewModel.connectedDevice == nil)
    }

    // MARK: - Bluetooth banner

    @Test func poweredOffShowsABannerThatEnablesBluetooth() async throws {
        let (viewModel, _, observation) = try await makeViewModel(availability: .poweredOff, devices: [])
        defer { observation.cancel() }

        #expect(viewModel.bannerMessage != nil)
        #expect(viewModel.bannerAction == .enableBluetooth)
    }

    @Test func unauthorizedShowsABannerThatOpensSettings() async throws {
        let (viewModel, _, observation) = try await makeViewModel(availability: .unauthorized, devices: [])
        defer { observation.cancel() }

        #expect(viewModel.bannerMessage != nil)
        guard case .openAppSettings = viewModel.bannerAction else {
            Issue.record("Expected .openAppSettings, got \(String(describing: viewModel.bannerAction))")
            return
        }
    }

    @Test func unsupportedShowsABannerWithoutAction() async throws {
        let (viewModel, _, observation) = try await makeViewModel(availability: .unsupported, devices: [])
        defer { observation.cancel() }

        #expect(viewModel.bannerMessage != nil)
        #expect(viewModel.bannerAction == nil)
    }

    @Test(arguments: [BluetoothAvailability.ready, .unknown])
    func noBannerWhenReadyOrUnknown(availability: BluetoothAvailability) async throws {
        let (viewModel, _, observation) = try await makeViewModel(availability: availability, devices: [])
        defer { observation.cancel() }

        #expect(viewModel.bannerMessage == nil)
        #expect(viewModel.bannerAction == nil)
    }

    // MARK: - Scanning

    @Test func scansWhileTheSheetIsShown() async throws {
        let (viewModel, service, observation) = try await makeViewModel(devices: [])
        defer { observation.cancel() }

        viewModel.onAppear()
        #expect(viewModel.isScanning)
        #expect(service.isScanning)
        #expect(service.startScanningCount == 1)

        viewModel.onDisappear()
        #expect(!viewModel.isScanning)
        #expect(!service.isScanning)
        #expect(service.stopScanningCount == 1)
    }

    @Test func scanningWhenReadyShowsTheIndicatorAndPairingHint() async throws {
        let (viewModel, _, observation) = try await makeViewModel(devices: [])
        defer { observation.cancel() }

        viewModel.onAppear()

        #expect(viewModel.showsScanningIndicator)
        #expect(viewModel.emptyStateMessage == "Make sure your instrument is on and in Bluetooth pairing mode.")
    }

    @Test func scanningWhenNotReadyHidesTheIndicator() async throws {
        let (viewModel, _, observation) = try await makeViewModel(availability: .poweredOff, devices: [])
        defer { observation.cancel() }

        viewModel.onAppear()

        #expect(viewModel.isScanning)
        #expect(!viewModel.showsScanningIndicator)
        #expect(viewModel.emptyStateMessage == "Bluetooth instruments appear here when Bluetooth is available.")
    }

    @Test func notScanningHidesTheIndicator() async throws {
        let (viewModel, _, observation) = try await makeViewModel(devices: [])
        defer { observation.cancel() }

        #expect(!viewModel.showsScanningIndicator)
    }

    // MARK: - Helpers

    /// Suspends until `condition` holds, failing after `timeout`.
    private func waitUntil(
        timeout: Duration = .seconds(2),
        sourceLocation: SourceLocation = #_sourceLocation,
        _ condition: () -> Bool
    ) async throws {
        let deadline = ContinuousClock.now + timeout
        while !condition() {
            guard ContinuousClock.now < deadline else {
                Issue.record("Condition not met within \(timeout)", sourceLocation: sourceLocation)
                return
            }
            try await Task.sleep(for: .milliseconds(10))
        }
    }
}
