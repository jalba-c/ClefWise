//
//  MIDIConnectionState.swift
//  ClefWise
//

import Foundation

nonisolated enum MIDIConnectionState: Hashable, Sendable {
    case disconnected
    case connecting
    case connected
    case failed(String)

    var isConnectedOrConnecting: Bool {
        switch self {
        case .connected, .connecting: true
        case .disconnected, .failed: false
        }
    }
}
