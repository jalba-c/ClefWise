//
//  StaffViewModel.swift
//  ClefWise
//

import Observation

/// Holds the note currently shown on the staff and picks new random ones.
@Observable
final class StaffViewModel {
    let clef: Clef
    private(set) var currentNote: StaffNote

    init(clef: Clef) {
        self.clef = clef
        self.currentNote = StaffNote.random(clef: clef)
    }

    /// Replaces the current note with a different random one.
    func nextNote() {
        currentNote = StaffNote.random(clef: clef, excluding: currentNote)
    }
}
