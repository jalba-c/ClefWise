//
//  BLEMIDIPacketParserTests.swift
//  ClefWiseTests
//

import Foundation
import Testing
@testable import ClefWise

struct BLEMIDIPacketParserTests {
    private func parse(_ bytes: [UInt8]) -> [MIDIMessage] {
        BLEMIDIPacketParser.messages(from: Data(bytes))
    }

    @Test func singleNoteOn() {
        // Header, timestamp, note on ch 1, C4, velocity 100.
        #expect(parse([0x80, 0x80, 0x90, 60, 100]) == [.noteOn(channel: 0, note: 60, velocity: 100)])
    }

    @Test func twoMessagesWithTheirOwnTimestampsAndStatus() {
        let messages = parse([0x80, 0x81, 0x90, 60, 100, 0x82, 0x80, 60, 0])
        #expect(messages == [
            .noteOn(channel: 0, note: 60, velocity: 100),
            .noteOff(channel: 0, note: 60, velocity: 0),
        ])
    }

    @Test func runningStatusWithoutTimestamps() {
        // A chord: one status, then data pairs only.
        let messages = parse([0x80, 0x80, 0x90, 60, 100, 64, 90, 67, 80])
        #expect(messages == [
            .noteOn(channel: 0, note: 60, velocity: 100),
            .noteOn(channel: 0, note: 64, velocity: 90),
            .noteOn(channel: 0, note: 67, velocity: 80),
        ])
    }

    @Test func runningStatusAfterANewTimestamp() {
        // A timestamp followed by a data byte keeps the previous status.
        let messages = parse([0x80, 0x80, 0x90, 60, 100, 0x85, 62, 100])
        #expect(messages == [
            .noteOn(channel: 0, note: 60, velocity: 100),
            .noteOn(channel: 0, note: 62, velocity: 100),
        ])
    }

    @Test func oneDataByteMessages() {
        let messages = parse([0x80, 0x80, 0xC0, 5, 0x80, 0x90, 60, 100])
        #expect(messages == [
            .programChange(channel: 0, program: 5),
            .noteOn(channel: 0, note: 60, velocity: 100),
        ])
    }

    @Test func unsupportedMessagesAreSkippedWithTheirData() {
        // Channel pressure (1 data byte) and poly aftertouch (2) are dropped; parsing continues.
        let messages = parse([0x80, 0x80, 0xD0, 50, 0x80, 0xA0, 60, 30, 0x80, 0x90, 60, 100])
        #expect(messages == [.noteOn(channel: 0, note: 60, velocity: 100)])
    }

    @Test func systemMessagesEndTheParse() {
        // SysEx start: the rest of the packet is ignored, earlier messages are kept.
        let messages = parse([0x80, 0x80, 0x90, 60, 100, 0x80, 0xF0, 0x7E, 0x00, 0xF7])
        #expect(messages == [.noteOn(channel: 0, note: 60, velocity: 100)])
    }

    @Test func truncatedMessageIsDropped() {
        #expect(parse([0x80, 0x80, 0x90, 60]) == [])
        #expect(parse([0x80, 0x80, 0x90, 60, 100, 0x80]) == [.noteOn(channel: 0, note: 60, velocity: 100)])
    }

    @Test(arguments: [
        [UInt8](),
        [0x80],              // header only
        [0x00, 0x80, 0x90, 60, 100], // header without bit 7
        [0x80, 60, 100],     // data before any status
    ])
    func invalidPacketsGiveNoMessages(bytes: [UInt8]) {
        #expect(parse(bytes) == [])
    }
}
