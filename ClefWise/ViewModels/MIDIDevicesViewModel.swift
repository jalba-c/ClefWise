//
//  MIDIDevicesViewModel.swift
//  ClefWise
//

import Foundation
import Observation
import UIKit

@Observable
final class MIDIDevicesViewModel {
    private(set) var devices: [BluetoothMIDIDevice] = []
    private(set) var availability: BluetoothAvailability = .unknown
    private(set) var isScanning = false
    private(set) var lastMessage: MIDIMessage?

    @ObservationIgnored private let bluetoothService: BluetoothMIDIServiceProtocol
    @ObservationIgnored private let inputService: MIDIInputServiceProtocol

    init(bluetoothService: BluetoothMIDIServiceProtocol, inputService: MIDIInputServiceProtocol) {
        self.bluetoothService = bluetoothService
        self.inputService = inputService
    }

    // MARK: - Derived state

    /// Connected devices first, then by signal strength.
    var sortedDevices: [BluetoothMIDIDevice] {
        devices.sorted { lhs, rhs in
            if lhs.state.isConnectedOrConnecting != rhs.state.isConnectedOrConnecting {
                return lhs.state.isConnectedOrConnecting
            }
            return (lhs.rssi ?? .min) > (rhs.rssi ?? .min)
        }
    }

    /// Devices connected or connecting, for the Connected section.
    var connectedDevices: [BluetoothMIDIDevice] {
        sortedDevices.filter(\.state.isConnectedOrConnecting)
    }

    /// Devices found but not connected, strongest signal first, for the Nearby section.
    var nearbyDevices: [BluetoothMIDIDevice] {
        sortedDevices.filter { !$0.state.isConnectedOrConnecting }
    }

    /// The connected instrument shown in the toolbar status button.
    /// Only Bluetooth devices are known here: `MIDIInputService` doesn't report wired sources.
    var connectedDevice: BluetoothMIDIDevice? {
        sortedDevices.first { $0.state == .connected }
    }

    var canScan: Bool { availability == .ready }

    var showsScanningIndicator: Bool { isScanning && canScan }

    var bannerMessage: String? {
        switch availability {
        case .ready, .unknown: nil
        case .poweredOff: "Turn on Bluetooth to find MIDI devices. Tap to open Bluetooth settings."
        case .unauthorized: "Allow Bluetooth access in Settings to find MIDI devices. Tap to open Settings."
        case .unsupported: "Bluetooth MIDI isn't supported on this device."
        }
    }

    enum BannerAction: Equatable {
        /// Open ClefWise's page in Settings (Bluetooth access denied).
        case openAppSettings(URL)
        /// Ask iOS to show its "Turn On Bluetooth" alert (Bluetooth off).
        case enableBluetooth
    }

    var bannerAction: BannerAction? {
        switch availability {
        case .unauthorized:
            URL(string: UIApplication.openSettingsURLString).map(BannerAction.openAppSettings)
        case .poweredOff:
            .enableBluetooth
        case .ready, .unknown, .unsupported:
            nil
        }
    }

    var emptyStateMessage: String {
        showsScanningIndicator
            ? "Make sure your instrument is on and in Bluetooth pairing mode."
            : "Bluetooth instruments appear here when Bluetooth is available."
    }

    // MARK: - Intents

    /// Follows Bluetooth availability, the device list and incoming messages
    /// until the calling task is cancelled. Runs for the app's lifetime, so the
    /// connection status stays current while the Instrument sheet is closed.
    func observe() async {
        let availabilityStream = bluetoothService.availability
        let devicesStream = bluetoothService.devices
        let messageStreams = [bluetoothService.messages, inputService.messages]
        await withTaskGroup(of: Void.self) { group in
            group.addTask { @MainActor [weak self] in
                for await availability in availabilityStream {
                    self?.availability = availability
                }
            }
            group.addTask { @MainActor [weak self] in
                for await devices in devicesStream {
                    self?.devices = devices
                }
            }
            for stream in messageStreams {
                group.addTask { @MainActor [weak self] in
                    for await message in stream {
                        self?.lastMessage = message
                    }
                }
            }
        }
    }

    /// Starts scanning while the Instrument sheet is shown.
    func onAppear() {
        startScanning()
    }

    /// Stops scanning when the Instrument sheet closes.
    func onDisappear() {
        stopScanning()
    }

    func enableBluetooth() {
        bluetoothService.requestBluetoothPowerOn()
    }

    func didTap(_ device: BluetoothMIDIDevice) {
        switch device.state {
        case .connected, .connecting:
            bluetoothService.disconnect(id: device.id)
        case .disconnected, .failed:
            bluetoothService.connect(id: device.id)
        }
    }

    // MARK: - Private

    private func startScanning() {
        isScanning = true
        bluetoothService.startScanning()
    }

    private func stopScanning() {
        isScanning = false
        bluetoothService.stopScanning()
    }
}
