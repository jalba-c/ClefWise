//
//  MIDIMessageTests.swift
//  ClefWiseTests
//

import Testing
@testable import ClefWise

struct MIDIMessageTests {
    // MARK: - Status bytes

    @Test func noteOnKeepsChannelNoteAndVelocity() {
        #expect(MIDIMessage(status: 0x93, data1: 60, data2: 100) == .noteOn(channel: 3, note: 60, velocity: 100))
    }

    @Test func noteOnWithZeroVelocityIsNoteOff() {
        #expect(MIDIMessage(status: 0x90, data1: 60, data2: 0) == .noteOff(channel: 0, note: 60, velocity: 0))
    }

    @Test func noteOff() {
        #expect(MIDIMessage(status: 0x8F, data1: 64, data2: 40) == .noteOff(channel: 15, note: 64, velocity: 40))
    }

    @Test func controlChange() {
        #expect(MIDIMessage(status: 0xB1, data1: 64, data2: 127) == .controlChange(channel: 1, controller: 64, value: 127))
    }

    @Test func programChange() {
        #expect(MIDIMessage(status: 0xC2, data1: 5) == .programChange(channel: 2, program: 5))
    }

    @Test(arguments: [
        (UInt8(0x00), UInt8(0x40), UInt16(8192)),  // center
        (UInt8(0x00), UInt8(0x00), UInt16(0)),     // lowest
        (UInt8(0x7F), UInt8(0x7F), UInt16(16383)), // highest
    ])
    func pitchBendCombinesLSBAndMSB(lsb: UInt8, msb: UInt8, value: UInt16) {
        #expect(MIDIMessage(status: 0xE0, data1: lsb, data2: msb) == .pitchBend(channel: 0, value: value))
    }

    /// Poly aftertouch, channel pressure, system messages and data bytes aren't supported.
    @Test(arguments: [UInt8(0xA0), 0xD0, 0xF0, 0xF8, 0x40])
    func unsupportedStatusIsNil(status: UInt8) {
        #expect(MIDIMessage(status: status, data1: 60, data2: 60) == nil)
    }

    // MARK: - UMP words

    @Test func umpMIDI1ChannelVoiceWord() {
        // Type 2, group 0, note on channel 4, note 60, velocity 100.
        #expect(MIDIMessage(umpWord: 0x2094_3C64) == .noteOn(channel: 4, note: 60, velocity: 100))
    }

    @Test func umpWordMasksDataBytesTo7Bits() {
        #expect(MIDIMessage(umpWord: 0x2090_BCE4) == .noteOn(channel: 0, note: 60, velocity: 100))
    }

    @Test(arguments: [UInt32(0x1090_3C64), 0x4090_3C64, 0x0000_0000])
    func umpWordOfOtherTypesIsNil(word: UInt32) {
        #expect(MIDIMessage(umpWord: word) == nil)
    }

    // MARK: - Names

    @Test(arguments: [(UInt8(60), "C4"), (61, "C♯4"), (21, "A0"), (0, "C-1"), (127, "G9")])
    func noteName(note: UInt8, name: String) {
        #expect(MIDIMessage.noteName(note) == name)
    }

    @Test func descriptionsUseOneBasedChannels() {
        #expect(MIDIMessage.noteOn(channel: 0, note: 60, velocity: 96).description == "Note On C4 vel 96 · ch 1")
        #expect(MIDIMessage.pitchBend(channel: 15, value: 8192).description == "Pitch Bend 0 · ch 16")
    }
}
