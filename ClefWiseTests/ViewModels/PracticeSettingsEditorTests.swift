//
//  PracticeSettingsEditorTests.swift
//  ClefWiseTests
//

import Testing
@testable import ClefWise

@MainActor
struct PracticeSettingsEditorTests {
    @Test func startsWithTheCurrentSettings() {
        var settings = PracticeSettings.standard
        settings.clef = .bass
        let editor = PracticeSettingsEditor(settings: settings) { _ in }

        #expect(editor.draft == settings)
        #expect(editor.allLettersSelected)
        #expect(editor.canSave)
    }

    @Test func togglingLettersEditsTheDraft() {
        let editor = PracticeSettingsEditor(settings: .standard) { _ in }

        editor.toggle("C")
        #expect(!editor.isSelected("C"))
        #expect(!editor.allLettersSelected)

        editor.toggle("C")
        #expect(editor.isSelected("C"))
        #expect(editor.allLettersSelected)
    }

    @Test func noLettersBlocksSaving() {
        var saved: [PracticeSettings] = []
        let editor = PracticeSettingsEditor(settings: .standard) { saved.append($0) }

        for letter in StaffNote.letters {
            editor.toggle(letter)
        }
        editor.save()

        #expect(!editor.canSave)
        #expect(editor.lettersFooter == "Choose at least one note.")
        #expect(saved.isEmpty)
    }

    @Test func selectAllRestoresEveryLetter() {
        var settings = PracticeSettings.standard
        settings.letters = ["E"]
        let editor = PracticeSettingsEditor(settings: settings) { _ in }

        editor.selectAllLetters()

        #expect(editor.draft.letters == Set(StaffNote.letters))
    }

    @Test func saveHandsOverTheDraft() {
        var saved: [PracticeSettings] = []
        let editor = PracticeSettingsEditor(settings: .standard) { saved.append($0) }

        editor.draft.clef = .bass
        editor.draft.notation = .solfege
        editor.toggle("B")
        editor.save()

        #expect(saved == [editor.draft])
    }

    /// Cancel discards the editor: the exercise keeps its settings and progress.
    @Test func discardingTheEditorChangesNothing() throws {
        let store = MockPracticeSettingsStore()
        let viewModel = StaffViewModel(
            settingsStore: store,
            bluetoothService: MockBluetoothMIDIService(),
            inputService: MockMIDIInputService()
        )
        let notes = viewModel.notes

        do {
            let editor = PracticeSettingsEditor(settings: viewModel.settings, onSave: viewModel.apply)
            editor.draft.clef = .bass
            editor.toggle("C")
        }

        #expect(viewModel.settings == .standard)
        #expect(viewModel.notes == notes)
        #expect(store.savedSettings.isEmpty)
    }

    @Test func savingIntoTheViewModelAppliesAndStores() {
        let store = MockPracticeSettingsStore()
        let viewModel = StaffViewModel(
            settingsStore: store,
            bluetoothService: MockBluetoothMIDIService(),
            inputService: MockMIDIInputService()
        )
        let editor = PracticeSettingsEditor(settings: viewModel.settings, onSave: viewModel.apply)

        editor.draft.clef = .bass
        editor.save()

        #expect(viewModel.clef == .bass)
        #expect(store.savedSettings.last?.clef == .bass)
    }
}
