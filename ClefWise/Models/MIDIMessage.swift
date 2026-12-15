//
//  MIDIMessage.swift
//  ClefWise
//

import Foundation

/// A MIDI 1.0 channel voice message. Channels are 0-based (0...15).
nonisolated enum MIDIMessage: Hashable, Sendable {
    case noteOn(channel: UInt8, note: UInt8, velocity: UInt8)
    case noteOff(channel: UInt8, note: UInt8, velocity: UInt8)
    case controlChange(channel: UInt8, controller: UInt8, value: UInt8)
    case programChange(channel: UInt8, program: UInt8)
    case pitchBend(channel: UInt8, value: UInt16)

    /// Parses a Universal MIDI Packet word of message type 0x2 (MIDI 1.0 channel voice).
    init?(umpWord word: UInt32) {
        guard word >> 28 == 0x2 else { return nil }
        self.init(
            status: UInt8((word >> 16) & 0xFF),
            data1: UInt8((word >> 8) & 0x7F),
            data2: UInt8(word & 0x7F)
        )
    }

    /// Builds a message from a MIDI 1.0 status byte and its data bytes.
    init?(status statusByte: UInt8, data1: UInt8, data2: UInt8 = 0) {
        let status = statusByte & 0xF0
        let channel = statusByte & 0x0F

        switch status {
        case 0x90 where data2 > 0:
            self = .noteOn(channel: channel, note: data1, velocity: data2)
        case 0x90, 0x80:
            self = .noteOff(channel: channel, note: data1, velocity: data2)
        case 0xB0:
            self = .controlChange(channel: channel, controller: data1, value: data2)
        case 0xC0:
            self = .programChange(channel: channel, program: data1)
        case 0xE0:
            self = .pitchBend(channel: channel, value: UInt16(data2) << 7 | UInt16(data1))
        default:
            return nil
        }
    }

    /// Number of 32-bit words in a UMP message, indexed by message type (top 4 bits).
    static let umpWordCount: [Int] = [1, 1, 1, 2, 2, 4, 1, 1, 2, 2, 2, 3, 3, 4, 4, 4]
}

nonisolated extension MIDIMessage: CustomStringConvertible {
    private static let noteNames = ["C", "C♯", "D", "D♯", "E", "F", "F♯", "G", "G♯", "A", "A♯", "B"]

    static func noteName(_ note: UInt8) -> String {
        "\(noteNames[Int(note) % 12])\(Int(note) / 12 - 1)"
    }

    var description: String {
        switch self {
        case let .noteOn(ch, note, vel):
            "Note On \(Self.noteName(note)) vel \(vel) · ch \(ch + 1)"
        case let .noteOff(ch, note, _):
            "Note Off \(Self.noteName(note)) · ch \(ch + 1)"
        case let .controlChange(ch, cc, value):
            "CC \(cc) = \(value) · ch \(ch + 1)"
        case let .programChange(ch, program):
            "Program \(program) · ch \(ch + 1)"
        case let .pitchBend(ch, value):
            "Pitch Bend \(Int(value) - 8192) · ch \(ch + 1)"
        }
    }
}
