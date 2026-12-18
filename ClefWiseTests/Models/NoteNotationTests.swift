//
//  NoteNotationTests.swift
//  ClefWiseTests
//

import Testing
@testable import ClefWise

@MainActor
struct NoteNotationTests {
    @Test func lettersKeepTheLetter() {
        #expect(StaffNote.letters.map(NoteNotation.letters.name(forLetter:)) == StaffNote.letters)
    }

    @Test func solfegeNamesEveryLetter() {
        #expect(StaffNote.letters.map(NoteNotation.solfege.name(forLetter:)) == ["Do", "Re", "Mi", "Fa", "Sol", "La", "Si"])
    }

    @Test func unknownLetterIsReturnedAsIs() {
        #expect(NoteNotation.solfege.name(forLetter: "H") == "H")
    }

    @Test func titles() {
        #expect(NoteNotation.letters.title == "C D E")
        #expect(NoteNotation.solfege.title == "Do Re Mi")
    }

    /// Saved settings depend on these raw values.
    @Test func rawValuesAreStable() {
        #expect(NoteNotation.allCases.map(\.rawValue) == ["letters", "solfege"])
    }
}
