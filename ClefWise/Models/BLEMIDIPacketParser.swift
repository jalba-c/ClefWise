//
//  BLEMIDIPacketParser.swift
//  ClefWise
//

import Foundation

/// Parses packets from the BLE MIDI I/O characteristic (Bluetooth LE MIDI spec).
///
/// Layout: `header` then repeated `[timestamp] [status] data…`. Header and timestamp
/// bytes have bit 7 set; running status lets data bytes follow without a new status.
nonisolated enum BLEMIDIPacketParser {
    static func messages(from data: Data) -> [MIDIMessage] {
        let bytes = [UInt8](data)
        guard bytes.count > 1, bytes[0] & 0x80 != 0 else { return [] }

        var messages: [MIDIMessage] = []
        var runningStatus: UInt8 = 0
        var index = 1

        while index < bytes.count {
            if bytes[index] & 0x80 != 0 {
                // Timestamp byte; a following byte with bit 7 set is a new status.
                index += 1
                guard index < bytes.count else { break }
                if bytes[index] & 0x80 != 0 {
                    runningStatus = bytes[index]
                    index += 1
                }
            }

            // System and SysEx messages aren't needed; ignore the rest of the packet.
            guard runningStatus >= 0x80, runningStatus < 0xF0 else { break }

            let length = dataLength(for: runningStatus)
            guard index + length <= bytes.count else { break }
            let data1 = bytes[index]
            let data2 = length == 2 ? bytes[index + 1] : 0
            if let message = MIDIMessage(status: runningStatus, data1: data1, data2: data2) {
                messages.append(message)
            }
            index += length
        }
        return messages
    }

    private static func dataLength(for status: UInt8) -> Int {
        switch status & 0xF0 {
        case 0xC0, 0xD0: 1
        default: 2
        }
    }
}
