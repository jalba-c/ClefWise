//
//  MockMIDIServices.swift
//  ClefWise
//

// Mocks for previews and tests only: left out of Release builds.
#if DEBUG

import Foundation

/// In-memory Bluetooth MIDI service for previews and tests.
final class MockBluetoothMIDIService: BluetoothMIDIServiceProtocol {
    private let availabilityBroadcaster: StreamBroadcaster<BluetoothAvailability>
    private let devicesBroadcaster: StreamBroadcaster<[BluetoothMIDIDevice]>
    private var store: [BluetoothMIDIDevice]

    var availability: AsyncStream<BluetoothAvailability> { availabilityBroadcaster.stream() }
    var devices: AsyncStream<[BluetoothMIDIDevice]> { devicesBroadcaster.stream() }
    private let messagesBroadcaster = StreamBroadcaster<MIDIMessage>(replaysLatest: false)
    var messages: AsyncStream<MIDIMessage> { messagesBroadcaster.stream() }

    func send(_ message: MIDIMessage) { messagesBroadcaster.send(message) }

    init(availability: BluetoothAvailability = .ready, devices: [BluetoothMIDIDevice] = MockBluetoothMIDIService.sampleDevices) {
        availabilityBroadcaster = StreamBroadcaster(initial: availability)
        devicesBroadcaster = StreamBroadcaster(initial: devices)
        store = devices
    }

    /// Whether the last scanning call started scanning; for tests.
    private(set) var isScanning = false
    private(set) var startScanningCount = 0
    private(set) var stopScanningCount = 0

    func startScanning() {
        isScanning = true
        startScanningCount += 1
    }

    func stopScanning() {
        isScanning = false
        stopScanningCount += 1
    }

    func connect(id: UUID) { setState(.connected, for: id) }
    func disconnect(id: UUID) { setState(.disconnected, for: id) }
    func requestBluetoothPowerOn() { availabilityBroadcaster.send(.ready) }

    private func setState(_ state: MIDIConnectionState, for id: UUID) {
        guard let index = store.firstIndex(where: { $0.id == id }) else { return }
        store[index].state = state
        devicesBroadcaster.send(store)
    }

    static let sampleDevices: [BluetoothMIDIDevice] = [
        BluetoothMIDIDevice(id: UUID(), name: "Roland FP-30X", rssi: -48, state: .connected),
        BluetoothMIDIDevice(id: UUID(), name: "Yamaha MD-BT01", rssi: -67, state: .disconnected),
        BluetoothMIDIDevice(id: UUID(), name: "CME WIDI Master", rssi: -81, state: .connecting),
        BluetoothMIDIDevice(id: UUID(), name: "Korg microKEY Air", rssi: nil, state: .failed("Peer removed pairing information")),
    ]
}

final class MockMIDIInputService: MIDIInputServiceProtocol {
    private let broadcaster = StreamBroadcaster<MIDIMessage>(initial: .noteOn(channel: 0, note: 60, velocity: 96))

    var messages: AsyncStream<MIDIMessage> { broadcaster.stream() }

    func send(_ message: MIDIMessage) { broadcaster.send(message) }
}

#endif
