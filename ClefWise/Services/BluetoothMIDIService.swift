//
//  BluetoothMIDIService.swift
//  ClefWise
//

import CoreBluetooth
import Foundation

/// Core Bluetooth manager for BLE MIDI devices. Once a peripheral is connected,
/// iOS publishes it as Core MIDI endpoints (picked up by `MIDIInputService`).
final class BluetoothMIDIService: NSObject, BluetoothMIDIServiceProtocol {
    /// Standard BLE MIDI service UUID.
    nonisolated static let midiServiceUUID = CBUUID(string: "03B80E5A-EDE8-4B33-A751-6CE34EC4C700")
    /// BLE MIDI I/O characteristic: notifies with incoming MIDI packets.
    nonisolated static let midiIOCharacteristicUUID = CBUUID(string: "7772E5DB-3868-4112-A1A9-F2669D106BF3")

    private var central: CBCentralManager!
    private var peripherals: [UUID: CBPeripheral] = [:]
    private var deviceStore: [UUID: BluetoothMIDIDevice] = [:]
    private var wantsScanning = false

    private let availabilityBroadcaster = StreamBroadcaster<BluetoothAvailability>(initial: .unknown)
    private let devicesBroadcaster = StreamBroadcaster<[BluetoothMIDIDevice]>(initial: [])
    private let messagesBroadcaster = StreamBroadcaster<MIDIMessage>(replaysLatest: false)

    var availability: AsyncStream<BluetoothAvailability> { availabilityBroadcaster.stream() }
    var devices: AsyncStream<[BluetoothMIDIDevice]> { devicesBroadcaster.stream() }
    var messages: AsyncStream<MIDIMessage> { messagesBroadcaster.stream() }

    override init() {
        super.init()
        makeCentral(showPowerAlert: false)
    }

    private func makeCentral(showPowerAlert: Bool) {
        central = CBCentralManager(
            delegate: self,
            queue: .main,
            options: [CBCentralManagerOptionShowPowerAlertKey: showPowerAlert]
        )
    }

    // MARK: - Public API

    func startScanning() {
        wantsScanning = true
        beginScanIfPossible()
    }

    func stopScanning() {
        wantsScanning = false
        if central.isScanning {
            central.stopScan()
        }
    }

    func connect(id: UUID) {
        guard let peripheral = peripherals[id] else { return }
        update(id) { $0.state = .connecting }
        central.connect(peripheral)
    }

    func disconnect(id: UUID) {
        guard let peripheral = peripherals[id] else { return }
        central.cancelPeripheralConnection(peripheral)
    }

    func requestBluetoothPowerOn() {
        guard central.state == .poweredOff else { return }
        // iOS only shows the power alert when a central is created, so replace it.
        // Peripherals belong to the central that found them, so drop them too.
        central.delegate = nil
        peripherals.removeAll()
        deviceStore.removeAll()
        publishDevices()
        makeCentral(showPowerAlert: true)
    }

    // MARK: - Private

    private func beginScanIfPossible() {
        guard wantsScanning, central.state == .poweredOn else { return }
        addAlreadyConnectedPeripherals()
        central.scanForPeripherals(
            withServices: [Self.midiServiceUUID],
            options: [CBCentralManagerScanOptionAllowDuplicatesKey: true]
        )
    }

    /// Peripherals connected by the system or other apps don't advertise, so list them explicitly.
    private func addAlreadyConnectedPeripherals() {
        for peripheral in central.retrieveConnectedPeripherals(withServices: [Self.midiServiceUUID]) {
            upsert(peripheral, name: nil, rssi: nil)
            // Connected by the system: connect our central too, so we can subscribe to its MIDI data.
            if peripheral.state == .connected {
                central.connect(peripheral)
            }
        }
    }

    private func upsert(_ peripheral: CBPeripheral, name: String?, rssi: Int?) {
        peripherals[peripheral.identifier] = peripheral
        let state = Self.connectionState(of: peripheral)
        let resolvedName = name ?? peripheral.name ?? "Unknown MIDI Device"

        if var device = deviceStore[peripheral.identifier] {
            device.name = name ?? device.name
            device.rssi = rssi ?? device.rssi
            if case .failed = device.state, state == .disconnected {
                // Keep the failure visible until the user retries.
            } else {
                device.state = state
            }
            guard device != deviceStore[peripheral.identifier] else { return }
            deviceStore[peripheral.identifier] = device
        } else {
            deviceStore[peripheral.identifier] = BluetoothMIDIDevice(
                id: peripheral.identifier, name: resolvedName, rssi: rssi, state: state
            )
        }
        publishDevices()
    }

    private func update(_ id: UUID, _ change: (inout BluetoothMIDIDevice) -> Void) {
        guard var device = deviceStore[id] else { return }
        change(&device)
        deviceStore[id] = device
        publishDevices()
    }

    private func publishDevices() {
        devicesBroadcaster.send(deviceStore.values.sorted { $0.name < $1.name })
    }

    private static func connectionState(of peripheral: CBPeripheral) -> MIDIConnectionState {
        switch peripheral.state {
        case .connected: .connected
        case .connecting: .connecting
        case .disconnected, .disconnecting: .disconnected
        @unknown default: .disconnected
        }
    }

    private static func availability(for state: CBManagerState) -> BluetoothAvailability {
        switch state {
        case .poweredOn: .ready
        case .poweredOff, .resetting: .poweredOff
        case .unauthorized: .unauthorized
        case .unsupported: .unsupported
        case .unknown: .unknown
        @unknown default: .unknown
        }
    }
}

// MARK: - CBCentralManagerDelegate

// The central is created with `queue: .main`, so every callback arrives on the main actor.
extension BluetoothMIDIService: CBCentralManagerDelegate {
    nonisolated func centralManagerDidUpdateState(_ central: CBCentralManager) {
        MainActor.assumeIsolated {
            availabilityBroadcaster.send(Self.availability(for: central.state))
            if central.state == .poweredOn {
                beginScanIfPossible()
            } else {
                for id in deviceStore.keys {
                    update(id) { $0.state = .disconnected }
                }
            }
        }
    }

    nonisolated func centralManager(
        _ central: CBCentralManager,
        didDiscover peripheral: CBPeripheral,
        advertisementData: [String: Any],
        rssi RSSI: NSNumber
    ) {
        let advertisedName = advertisementData[CBAdvertisementDataLocalNameKey] as? String
        let rssi = RSSI.intValue
        MainActor.assumeIsolated {
            // 127 means the RSSI is unavailable.
            upsert(peripheral, name: advertisedName, rssi: rssi == 127 ? nil : rssi)
        }
    }

    nonisolated func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        MainActor.assumeIsolated {
            update(peripheral.identifier) { $0.state = .connected }
            peripheral.delegate = self
            peripheral.discoverServices([Self.midiServiceUUID])
        }
    }

    nonisolated func centralManager(
        _ central: CBCentralManager,
        didFailToConnect peripheral: CBPeripheral,
        error: Error?
    ) {
        let message = error?.localizedDescription ?? "Connection failed"
        MainActor.assumeIsolated {
            update(peripheral.identifier) { $0.state = .failed(message) }
        }
    }

    nonisolated func centralManager(
        _ central: CBCentralManager,
        didDisconnectPeripheral peripheral: CBPeripheral,
        error: Error?
    ) {
        MainActor.assumeIsolated {
            update(peripheral.identifier) { $0.state = .disconnected }
        }
    }
}

// MARK: - CBPeripheralDelegate

// Discovers the MIDI I/O characteristic and subscribes to it. Subscribing also triggers
// iOS's pairing prompt when the instrument requires it.
extension BluetoothMIDIService: CBPeripheralDelegate {
    nonisolated func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        MainActor.assumeIsolated {
            guard error == nil, let service = peripheral.services?.first(where: { $0.uuid == Self.midiServiceUUID }) else {
                update(peripheral.identifier) { $0.state = .failed(error?.localizedDescription ?? "MIDI service not found") }
                return
            }
            peripheral.discoverCharacteristics([Self.midiIOCharacteristicUUID], for: service)
        }
    }

    nonisolated func peripheral(
        _ peripheral: CBPeripheral,
        didDiscoverCharacteristicsFor service: CBService,
        error: Error?
    ) {
        MainActor.assumeIsolated {
            guard error == nil,
                  let characteristic = service.characteristics?.first(where: { $0.uuid == Self.midiIOCharacteristicUUID })
            else {
                update(peripheral.identifier) { $0.state = .failed(error?.localizedDescription ?? "MIDI characteristic not found") }
                return
            }
            peripheral.setNotifyValue(true, for: characteristic)
        }
    }

    nonisolated func peripheral(
        _ peripheral: CBPeripheral,
        didUpdateNotificationStateFor characteristic: CBCharacteristic,
        error: Error?
    ) {
        guard let error else { return }
        let message = error.localizedDescription
        MainActor.assumeIsolated {
            update(peripheral.identifier) { $0.state = .failed(message) }
        }
    }

    nonisolated func peripheral(
        _ peripheral: CBPeripheral,
        didUpdateValueFor characteristic: CBCharacteristic,
        error: Error?
    ) {
        guard error == nil, characteristic.uuid == Self.midiIOCharacteristicUUID, let value = characteristic.value else { return }
        let messages = BLEMIDIPacketParser.messages(from: value)
        MainActor.assumeIsolated {
            for message in messages {
                messagesBroadcaster.send(message)
            }
        }
    }
}
