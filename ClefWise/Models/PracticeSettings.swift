//
//  PracticeSettings.swift
//  ClefWise
//

/// The choices that shape a staff exercise, saved between launches.
struct PracticeSettings: Codable, Equatable, Sendable {
    /// The clef the notes are drawn on.
    var clef: Clef
    /// Letters the set may use, in every octave on the staff.
    var letters: Set<String>
    /// Whether the set may use notes on two ledger lines above and below the staff.
    var usesExtendedRange: Bool
    /// How note names are written on the staff labels and in settings.
    var notation: NoteNotation

    /// Treble clef, every letter, standard range, letter names.
    static let standard = PracticeSettings(
        clef: .treble,
        letters: Set(StaffNote.letters),
        usesExtendedRange: false,
        notation: .letters
    )

    /// A one-line summary such as "All notes · Standard range · C D E" or "C E G · Two ledger lines · Do Re Mi".
    var summary: String {
        let notes = letters.isSuperset(of: StaffNote.letters)
            ? "All notes"
            : StaffNote.letters.filter(letters.contains).map(notation.name(forLetter:)).joined(separator: " ")
        let range = usesExtendedRange ? "Two ledger lines" : "Standard range"
        return [notes, range, notation.title].joined(separator: " · ")
    }

    /// Both ranges for this clef, the active one first, such as "C4 to B5 now · A3 to C6 when on".
    var rangeFooter: String {
        let standard = rangeDescription(extended: false)
        let extended = rangeDescription(extended: true)
        return usesExtendedRange
            ? "\(extended) now · \(standard) when off"
            : "\(standard) now · \(extended) when on"
    }

    /// Lowest to highest note of a range on this clef, in this notation, such as "C4 to B5".
    func rangeDescription(extended: Bool) -> String {
        let notes = StaffNote.all(clef: clef, extendedRange: extended)
        guard let low = notes.first, let high = notes.last else { return "" }
        return "\(low.name(in: notation)) to \(high.name(in: notation))"
    }
}
