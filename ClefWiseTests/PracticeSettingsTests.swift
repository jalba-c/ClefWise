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
}
