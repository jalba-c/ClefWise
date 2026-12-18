//
//  PracticeSettingsTests.swift
//  ClefWiseTests
//

import Testing
@testable import ClefWise

@MainActor
struct PracticeSettingsTests {
    @Test func standardSummary() {
        #expect(PracticeSettings.standard.summary == "All notes · Standard range · C D E")
    }

    @Test func summaryListsChosenLettersInOrderAndNotation() {
        let settings = PracticeSettings(clef: .bass, letters: ["G", "C", "E"], usesExtendedRange: true, notation: .solfege)
        #expect(settings.summary == "Do Mi Sol · Two ledger lines · Do Re Mi")
    }

    @Test(arguments: [
        (Clef.treble, false, NoteNotation.letters, "C4 to B5 now · A3 to C6 when on"),
        (Clef.treble, true, NoteNotation.letters, "A3 to C6 now · C4 to B5 when off"),
        (Clef.bass, false, NoteNotation.letters, "E2 to D4 now · C2 to E4 when on"),
        (Clef.bass, true, NoteNotation.solfege, "Do2 to Mi4 now · Mi2 to Re4 when off"),
    ])
    func rangeFooter(clef: Clef, extended: Bool, notation: NoteNotation, expected: String) {
        let settings = PracticeSettings(clef: clef, letters: ["C"], usesExtendedRange: extended, notation: notation)
        #expect(settings.rangeFooter == expected)
    }
}
