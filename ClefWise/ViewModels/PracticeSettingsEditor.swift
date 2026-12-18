//
//  PracticeSettingsEditor.swift
//  ClefWise
//

import Observation

/// A draft of the practice settings for the settings sheet. Nothing reaches the exercise
/// until `save()`; discarding the editor (Cancel) leaves the current settings unchanged.
@Observable
final class PracticeSettingsEditor {
    var draft: PracticeSettings

    @ObservationIgnored private let onSave: (PracticeSettings) -> Void

    /// - Parameters:
    ///   - settings: The settings in use, copied into the draft.
    ///   - onSave: Receives the draft on `save()`, such as `StaffViewModel.apply(_:)`.
    init(settings: PracticeSettings, onSave: @escaping (PracticeSettings) -> Void) {
        draft = settings
        self.onSave = onSave
    }

    /// Done is allowed only with at least one letter chosen.
    var canSave: Bool { !draft.letters.isEmpty }

    var allLettersSelected: Bool { draft.letters.isSuperset(of: StaffNote.letters) }

    /// Footer for the letters section.
    var lettersFooter: String {
        canSave
            ? "Every octave of the chosen notes is used. Changing clef, range or notes starts a new set."
            : "Choose at least one note."
    }

    func isSelected(_ letter: String) -> Bool { draft.letters.contains(letter) }

    func toggle(_ letter: String) {
        if draft.letters.contains(letter) {
            draft.letters.remove(letter)
        } else {
            draft.letters.insert(letter)
        }
    }

    func selectAllLetters() {
        draft.letters = Set(StaffNote.letters)
    }

    /// Hands the draft to `onSave`. Does nothing while no letter is chosen.
    func save() {
        guard canSave else { return }
        onSave(draft)
    }
}
