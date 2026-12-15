//
//  BluetoothMIDIDevice.swift
//  ClefWise
//

import Foundation

nonisolated struct BluetoothMIDIDevice: Identifiable, Hashable, Sendable {
    /// The Core Bluetooth peripheral identifier.
    let id: UUID
    var name: String
    var rssi: Int?
    var state: MIDIConnectionState
}

nonisolated enum BluetoothAvailability: Hashable, Sendable {
    case unknown
    case poweredOff
    case unauthorized
    case unsupported
    case ready
}
