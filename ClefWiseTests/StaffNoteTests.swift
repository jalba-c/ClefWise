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

    // MARK: - Random notes

    @Test(arguments: [UInt64(1), 42, 2026])
    func randomNeverReturnsTheExcludedNoteWhenOthersExist(seed: UInt64) throws {
        var generator = SeededRandomNumberGenerator(seed: seed)
        let pool = StaffNote.all(clef: .treble, extendedRange: false)
        let excluded = try #require(pool.first)

        for _ in 0..<200 {
            let note = try #require(StaffNote.random(from: pool, excluding: excluded, using: &generator))
            #expect(note != excluded)
            #expect(pool.contains(note))
        }
    }

    @Test func randomReturnsTheOnlyNoteEvenWhenExcluded() {
        var generator = SeededRandomNumberGenerator(seed: 7)
        let only = StaffNote(clef: .bass, position: 4)

        #expect(StaffNote.random(from: [only], excluding: only, using: &generator) == only)
    }

    @Test func randomFromAnEmptyPoolIsNil() {
        var generator = SeededRandomNumberGenerator(seed: 7)

        #expect(StaffNote.random(from: [], excluding: nil, using: &generator) == nil)
    }

    @Test func seededDrawsRepeat() {
        let pool = StaffNote.all(clef: .treble, extendedRange: true)
        var first = SeededRandomNumberGenerator(seed: 99)
        var second = SeededRandomNumberGenerator(seed: 99)

        let a = (0..<20).map { _ in StaffNote.random(from: pool, using: &first) }
        let b = (0..<20).map { _ in StaffNote.random(from: pool, using: &second) }
        #expect(a == b)
    }

    @Test(arguments: Clef.allCases)
    func midiNoteRoundTrips(clef: Clef) throws {
        for note in StaffNote.all(clef: clef, extendedRange: true) {
            let midiNote = try #require(UInt8(exactly: note.midiNote))
            #expect(StaffNote(clef: clef, midiNote: midiNote) == note)
        }
    }
}
