//
//  BluetoothMIDIServiceProtocol.swift
//  ClefWise
//

import Foundation

/// Discovers and connects Bluetooth LE MIDI peripherals.
protocol BluetoothMIDIServiceProtocol: AnyObject {
    /// Emits the current Bluetooth availability, then every change.
    var availability: AsyncStream<BluetoothAvailability> { get }
    /// Emits the current device list, then every change.
    var devices: AsyncStream<[BluetoothMIDIDevice]> { get }
    /// MIDI messages received from connected Bluetooth devices.
    var messages: AsyncStream<MIDIMessage> { get }

    func startScanning()
    func stopScanning()
    func connect(id: UUID)
    func disconnect(id: UUID)
    /// When Bluetooth is off, asks iOS to show its "Turn On Bluetooth" alert,
    /// whose Settings button opens Bluetooth settings.
    func requestBluetoothPowerOn()
}

/// Receives MIDI messages from every connected MIDI source.
protocol MIDIInputServiceProtocol: AnyObject {
    var messages: AsyncStream<MIDIMessage> { get }
}
