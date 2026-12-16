//
//  StaffNote.swift
//  ClefWise
//

/// A natural note placed on a staff by its vertical position.
struct StaffNote: Equatable {
    let clef: Clef
    /// 0 is the bottom line, 8 the top line; even positions are lines, odd are spaces.
    /// Negative positions sit below the staff, positions above 8 sit above it.
    let position: Int

    init(clef: Clef, position: Int) {
        self.clef = clef
        self.position = position
    }

    /// The natural note for a MIDI note number, or nil for a black key.
    init?(clef: Clef, midiNote: UInt8) {
        guard let letterIndex = Self.semitones.firstIndex(of: Int(midiNote) % 12) else { return nil }
        let octave = Int(midiNote) / 12 - 1
        self.init(clef: clef, position: octave * 7 + letterIndex - clef.bottomLineDiatonicIndex)
    }

    /// Positions a random note can take: the staff plus two ledger lines on each side.
    static let positions = -4...12

    private static let letters = ["C", "D", "E", "F", "G", "A", "B"]
    /// Semitones above C of each natural letter.
    private static let semitones = [0, 2, 4, 5, 7, 9, 11]

    /// Octave × 7 + letter index (C = 0).
    private var diatonicIndex: Int { clef.bottomLineDiatonicIndex + position }
    private var letterIndex: Int { ((diatonicIndex % 7) + 7) % 7 }

    var letter: String { Self.letters[letterIndex] }
    var octave: Int { (diatonicIndex - letterIndex) / 7 }
    /// Scientific pitch name, such as "G4".
    var name: String { "\(letter)\(octave)" }
    /// MIDI note number, such as 60 for C4.
    var midiNote: Int { (octave + 1) * 12 + Self.semitones[letterIndex] }

    /// Positions of the ledger lines between the staff and the note, if it lies outside the staff.
    var ledgerLinePositions: [Int] {
        if position <= -2 {
            Array(stride(from: -2, through: position, by: -2))
        } else if position >= 10 {
            Array(stride(from: 10, through: position, by: 2))
        } else {
            []
        }
    }

    /// A random note in `positions`, different from `excluded`.
    static func random(
        clef: Clef,
        excluding excluded: StaffNote? = nil,
        using generator: inout some RandomNumberGenerator
    ) -> StaffNote {
        let candidates = positions
            .map { StaffNote(clef: clef, position: $0) }
            .filter { $0 != excluded }
        return candidates.randomElement(using: &generator)!
    }

    static func random(clef: Clef, excluding excluded: StaffNote? = nil) -> StaffNote {
        var generator = SystemRandomNumberGenerator()
        return random(clef: clef, excluding: excluded, using: &generator)
    }
}
