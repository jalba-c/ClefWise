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

    /// A view model observing a mock service, once its device list has arrived.
    private func makeViewModel(
        devices: [BluetoothMIDIDevice]? = nil
    ) async throws -> (MIDIDevicesViewModel, MockBluetoothMIDIService, Task<Void, Never>) {
        let devices = devices ?? Self.devices
        let service = MockBluetoothMIDIService(devices: devices)
        let viewModel = MIDIDevicesViewModel(bluetoothService: service, inputService: MockMIDIInputService())
        let observation = Task { await viewModel.observe() }
        let deadline = ContinuousClock.now + .seconds(2)
        while viewModel.devices.count != devices.count && ContinuousClock.now < deadline {
            try await Task.sleep(for: .milliseconds(10))
        }
        return (viewModel, service, observation)
    }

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
        let deadline = ContinuousClock.now + .seconds(2)
        while viewModel.connectedDevice == nil && ContinuousClock.now < deadline {
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(viewModel.connectedDevice?.name == "Pairing")
    }
}
