//
//  StaffViewModelTests.swift
//  ClefWiseTests
//

import Testing
@testable import ClefWise

@MainActor
struct StaffViewModelTests {
    private let inputService = MockMIDIInputService()

    private func makeViewModel(
        settings: PracticeSettings? = nil,
        feedbackDuration: Duration = .seconds(60),
        newSetDelay: Duration = .seconds(60)
    ) -> (StaffViewModel, MockPracticeSettingsStore) {
        let store = MockPracticeSettingsStore(settings: settings ?? .standard)
        let viewModel = StaffViewModel(
            settingsStore: store,
            bluetoothService: MockBluetoothMIDIService(),
            inputService: inputService,
            feedbackDuration: feedbackDuration,
            newSetDelay: newSetDelay
        )
        return (viewModel, store)
    }

    /// Plays the current note directly on the view model.
    private func playCurrentNote(on viewModel: StaffViewModel) throws {
        let current = try #require(viewModel.currentNote)
        viewModel.handleNoteOn(try #require(UInt8(exactly: current.midiNote)))
    }

    // MARK: - Settings

    @Test func startsWithTheSavedSettings() {
        var saved = PracticeSettings.standard
        saved.clef = .bass
        saved.notation = .solfege
        let (viewModel, _) = makeViewModel(settings: saved)

        #expect(viewModel.settings == saved)
        #expect(viewModel.clef == .bass)
        #expect(viewModel.notes.count == StaffViewModel.noteCount)
        #expect(viewModel.notes.allSatisfy { $0.clef == .bass })
    }

    @Test func setClefStartsANewBassSetAndSaves() throws {
        let (viewModel, store) = makeViewModel()
        try playCurrentNote(on: viewModel)
        #expect(viewModel.currentIndex == 1)

        viewModel.setClef(.bass)

        #expect(viewModel.clef == .bass)
        #expect(viewModel.notes.count == StaffViewModel.noteCount)
        #expect(viewModel.notes.allSatisfy { $0.clef == .bass })
        #expect(viewModel.currentIndex == 0)
        #expect(store.savedSettings.last?.clef == .bass)
        #expect(store.savedSettings.count == 1)
    }

    @Test func setClefToTheCurrentClefChangesNothing() throws {
        let (viewModel, store) = makeViewModel()
        try playCurrentNote(on: viewModel)
        let notes = viewModel.notes

        viewModel.setClef(.treble)

        #expect(viewModel.notes == notes)
        #expect(viewModel.currentIndex == 1)
        #expect(store.savedSettings.isEmpty)
    }

    @Test func notationOnlyChangeKeepsNotesAndProgress() throws {
        let (viewModel, store) = makeViewModel()
        try playCurrentNote(on: viewModel)
        let notes = viewModel.notes

        var settings = viewModel.settings
        settings.notation = .solfege
        viewModel.apply(settings)

        #expect(viewModel.notation == .solfege)
        #expect(viewModel.notes == notes)
        #expect(viewModel.currentIndex == 1)
        #expect(store.savedSettings == [settings])
    }

    @Test func rangeOrLetterChangeStartsANewSet() throws {
        let (viewModel, store) = makeViewModel()
        try playCurrentNote(on: viewModel)

        var settings = viewModel.settings
        settings.letters = ["C"]
        settings.usesExtendedRange = true
        viewModel.apply(settings)

        #expect(viewModel.currentIndex == 0)
        #expect(viewModel.notes.allSatisfy { $0.letter == "C" })
        #expect(store.savedSettings == [settings])
    }

    @Test func emptyLettersAreIgnored() throws {
        let (viewModel, store) = makeViewModel()
        try playCurrentNote(on: viewModel)
        let notes = viewModel.notes

        var settings = viewModel.settings
        settings.letters = []
        settings.clef = .bass
        viewModel.apply(settings)

        #expect(viewModel.settings == .standard)
        #expect(viewModel.notes == notes)
        #expect(viewModel.currentIndex == 1)
        #expect(store.savedSettings.isEmpty)
    }

    // MARK: - Playing

    @Test func correctKeyOnBassAdvances() throws {
        var settings = PracticeSettings.standard
        settings.clef = .bass
        let (viewModel, _) = makeViewModel(settings: settings)

        try playCurrentNote(on: viewModel)

        #expect(viewModel.currentIndex == 1)
        #expect(viewModel.correctCount == 1)
        #expect(viewModel.wrongNote == nil)
    }

    @Test func wrongKeyIsShownThenCleared() async throws {
        let (viewModel, _) = makeViewModel(feedbackDuration: .milliseconds(50))
        let current = try #require(viewModel.currentNote)
        let wrong = StaffNote(clef: .treble, position: current.position == 0 ? 2 : 0)

        viewModel.handleNoteOn(try #require(UInt8(exactly: wrong.midiNote)))

        #expect(viewModel.wrongNote == wrong)
        #expect(viewModel.currentIndex == 0)
        try await waitUntil { viewModel.wrongNote == nil }
    }

    @Test func correctBassKeyFromTheMIDIInputAdvances() async throws {
        var settings = PracticeSettings.standard
        settings.clef = .bass
        let (viewModel, _) = makeViewModel(settings: settings)
        let observation = Task { await viewModel.observeMIDI() }
        defer { observation.cancel() }

        // The mock input replays a middle C to each new listener: wait until it is handled,
        // as either a correct or a wrong key, before playing.
        try await waitUntil { viewModel.currentIndex == 1 || viewModel.wrongNote != nil }
        let index = viewModel.currentIndex
        let current = try #require(viewModel.currentNote)

        inputService.send(.noteOn(channel: 0, note: try #require(UInt8(exactly: current.midiNote)), velocity: 96))

        try await waitUntil { viewModel.currentIndex == index + 1 }
        #expect(viewModel.wrongNote == nil)
    }

    @Test func finishingTheSetStartsANewOneAfterTheDelay() async throws {
        let (viewModel, _) = makeViewModel(newSetDelay: .milliseconds(50))
        let firstSet = viewModel.notes

        for _ in 0..<StaffViewModel.noteCount {
            try playCurrentNote(on: viewModel)
        }
        #expect(viewModel.isComplete)
        #expect(viewModel.currentIndex == StaffViewModel.noteCount)

        try await waitUntil { viewModel.currentIndex == 0 }
        #expect(viewModel.notes.count == StaffViewModel.noteCount)
        // 20 random notes from 14 matching the previous set exactly is vanishingly unlikely.
        #expect(viewModel.notes != firstSet)
    }

    @Test func keysWhileAFinishedSetWaitsAreIgnored() throws {
        let (viewModel, _) = makeViewModel()
        let notes = viewModel.notes
        for _ in 0..<StaffViewModel.noteCount {
            try playCurrentNote(on: viewModel)
        }

        viewModel.handleNoteOn(60)
        viewModel.handleNoteOn(62)

        #expect(viewModel.currentIndex == StaffViewModel.noteCount)
        #expect(viewModel.wrongNote == nil)
        #expect(viewModel.notes == notes)
    }

    @Test(arguments: Clef.allCases)
    func blackKeysAreIgnored(clef: Clef) {
        var settings = PracticeSettings.standard
        settings.clef = clef
        let (viewModel, _) = makeViewModel(settings: settings)

        viewModel.handleNoteOn(61)

        #expect(viewModel.currentIndex == 0)
        #expect(viewModel.wrongNote == nil)
    }

    @Test func correctKeyClearsAWrongNote() throws {
        let (viewModel, _) = makeViewModel()
        let current = try #require(viewModel.currentNote)
        let wrong = StaffNote(clef: .treble, position: current.position == 0 ? 2 : 0)
        viewModel.handleNoteOn(try #require(UInt8(exactly: wrong.midiNote)))
        #expect(viewModel.wrongNote == wrong)

        try playCurrentNote(on: viewModel)

        #expect(viewModel.wrongNote == nil)
        #expect(viewModel.currentIndex == 1)
    }

    // MARK: - Building sets

    @Test func newSetsNeverRepeatANoteBackToBack() {
        let (viewModel, _) = makeViewModel()
        for _ in 0..<50 {
            viewModel.newSet()
            #expect(viewModel.notes.count == StaffViewModel.noteCount)
            for (previous, next) in zip(viewModel.notes, viewModel.notes.dropFirst()) {
                #expect(previous != next)
            }
        }
    }

    @Test func newSetsUseOnlyTheChosenLetters() {
        var settings = PracticeSettings.standard
        settings.letters = ["C", "E"]
        let (viewModel, _) = makeViewModel(settings: settings)
        for _ in 0..<20 {
            viewModel.newSet()
            #expect(viewModel.notes.count == StaffViewModel.noteCount)
            #expect(viewModel.notes.allSatisfy { ["C", "E"].contains($0.letter) })
        }
    }

    @Test(arguments: Clef.allCases, [false, true])
    func aSingleLetterStillFillsTheSet(clef: Clef, extendedRange: Bool) {
        let settings = PracticeSettings(clef: clef, letters: ["G"], usesExtendedRange: extendedRange, notation: .letters)
        let (viewModel, _) = makeViewModel(settings: settings)

        #expect(viewModel.notes.count == StaffViewModel.noteCount)
        #expect(viewModel.notes.allSatisfy { $0.letter == "G" })
    }

    /// Suspends until `condition` holds, failing after `timeout`.
    private func waitUntil(
        timeout: Duration = .seconds(2),
        sourceLocation: SourceLocation = #_sourceLocation,
        _ condition: () -> Bool
    ) async throws {
        let deadline = ContinuousClock.now + timeout
        while !condition() {
            guard ContinuousClock.now < deadline else {
                Issue.record("Condition not met within \(timeout)", sourceLocation: sourceLocation)
                return
            }
            try await Task.sleep(for: .milliseconds(10))
        }
    }
}
