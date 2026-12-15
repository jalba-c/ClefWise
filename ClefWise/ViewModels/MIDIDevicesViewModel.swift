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
    @ObservationIgnored private var observationTasks: [Task<Void, Never>] = []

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
            : "Tap Scan to look for Bluetooth MIDI devices."
    }

    // MARK: - Intents

    func onAppear() {
        guard observationTasks.isEmpty else { return }
        observationTasks = [
            Task { [weak self, bluetoothService] in
                for await availability in bluetoothService.availability {
                    self?.availability = availability
                }
            },
            Task { [weak self, bluetoothService] in
                for await devices in bluetoothService.devices {
                    self?.devices = devices
                }
            },
            Task { [weak self, bluetoothService] in
                for await message in bluetoothService.messages {
                    self?.lastMessage = message
                }
            },
            Task { [weak self, inputService] in
                for await message in inputService.messages {
                    self?.lastMessage = message
                }
            },
        ]
        startScanning()
    }

    func onDisappear() {
        stopScanning()
        observationTasks.forEach { $0.cancel() }
        observationTasks = []
    }

    func enableBluetooth() {
        bluetoothService.requestBluetoothPowerOn()
    }

    func toggleScanning() {
        isScanning ? stopScanning() : startScanning()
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
