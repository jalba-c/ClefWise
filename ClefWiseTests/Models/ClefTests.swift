//
//  ClefTests.swift
//  ClefWiseTests
//

import Testing
@testable import ClefWise

@MainActor
struct ClefTests {
    @Test func lineLetters() {
        #expect(Clef.treble.lineNotes == ["E", "G", "B", "D", "F"])
        #expect(Clef.bass.lineNotes == ["G", "B", "D", "F", "A"])
    }

    /// The line letters must match the notes the staff places on those lines.
    @Test(arguments: Clef.allCases)
    func lineLettersMatchStaffPositions(clef: Clef) {
        let letters = [0, 2, 4, 6, 8].map { StaffNote(clef: clef, position: $0).letter }
        #expect(letters == clef.lineNotes)
    }

    @Test func bottomLineNotes() {
        #expect(StaffNote(clef: .treble, position: 0).name == "E4")
        #expect(StaffNote(clef: .bass, position: 0).name == "G2")
    }

    /// The clef's own line sits where its name says: G on treble's second line, F on bass's fourth.
    @Test func clefLines() {
        #expect(Clef.g.lineNotes[1] == "G")
        #expect(Clef.f.lineNotes[3] == "F")
    }

    @Test func labels() {
        #expect(Clef.allCases.map(\.title) == ["Treble", "Bass"])
        #expect(Clef.treble.name == "Treble clef (G clef)")
        #expect(Clef.bass.name == "Bass clef (F clef)")
        #expect(Clef.treble.symbol == "𝄞")
        #expect(Clef.bass.symbol == "𝄢")
    }

    /// Saved settings depend on these raw values.
    @Test func rawValuesAreStable() {
        #expect(Clef.allCases.map(\.rawValue) == ["treble", "bass"])
    }
}
