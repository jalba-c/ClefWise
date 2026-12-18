//
//  StaffNoteTests.swift
//  ClefWiseTests
//

import Testing
@testable import ClefWise

@MainActor
struct StaffNoteTests {
    @Test func bassG2SitsOnTheBottomLine() throws {
        let note = try #require(StaffNote(clef: .bass, midiNote: 43))
        #expect(note.name == "G2")
        #expect(note.position == 0)
        #expect(note.ledgerLinePositions.isEmpty)
    }

    @Test func bassMiddleCSitsOnOneLedgerLineAbove() throws {
        let note = try #require(StaffNote(clef: .bass, midiNote: 60))
        #expect(note.name == "C4")
        #expect(note.position == 10)
        #expect(note.ledgerLinePositions == [10])
    }

    @Test func trebleMiddleCSitsOnOneLedgerLineBelow() throws {
        let note = try #require(StaffNote(clef: .treble, midiNote: 60))
        #expect(note.name == "C4")
        #expect(note.position == -2)
        #expect(note.ledgerLinePositions == [-2])
    }

    @Test(arguments: [(false, "E2", "D4"), (true, "C2", "E4")])
    func bassRanges(extendedRange: Bool, low: String, high: String) {
        let notes = StaffNote.all(clef: .bass, extendedRange: extendedRange)
        #expect(notes.first?.name == low)
        #expect(notes.last?.name == high)
    }

    @Test(arguments: Clef.allCases, [UInt8(42), 61, 66, 70])
    func blackKeysHaveNoStaffNote(clef: Clef, midiNote: UInt8) {
        #expect(StaffNote(clef: clef, midiNote: midiNote) == nil)
    }

    @Test(arguments: Clef.allCases)
    func midiNoteRoundTrips(clef: Clef) throws {
        for note in StaffNote.all(clef: clef, extendedRange: true) {
            let midiNote = try #require(UInt8(exactly: note.midiNote))
            #expect(StaffNote(clef: clef, midiNote: midiNote) == note)
        }
    }
}
