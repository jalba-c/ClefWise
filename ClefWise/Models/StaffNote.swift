//
//  StaffNote.swift
//  ClefWise
//

/// A natural note placed on a staff by its vertical position.
struct StaffNote: Hashable {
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

    /// Positions a set can use by default: one ledger line below the staff to the space above
    /// the first ledger line on top (treble C4–B5, bass E2–D4).
    static let standardPositions = -2...11
    /// Positions a set can use with the extended range: two ledger lines on each side
    /// (treble A3–C6, bass C2–E4).
    static let extendedPositions = -4...12

    /// Natural note letters, C to B.
    static let letters = ["C", "D", "E", "F", "G", "A", "B"]
    /// Semitones above C of each natural letter.
    private static let semitones = [0, 2, 4, 5, 7, 9, 11]

    /// Octave × 7 + letter index (C = 0).
    private var diatonicIndex: Int { clef.bottomLineDiatonicIndex + position }
    private var letterIndex: Int { ((diatonicIndex % 7) + 7) % 7 }

    var letter: String { Self.letters[letterIndex] }
    var octave: Int { (diatonicIndex - letterIndex) / 7 }
    /// Scientific pitch name, such as "G4".
    var name: String { name(in: .letters) }

    /// Pitch name in `notation`, such as "G4" or "Sol4".
    func name(in notation: NoteNotation) -> String { "\(notation.name(forLetter: letter))\(octave)" }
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

    /// Every note a set can use on this clef, low to high.
    static func all(clef: Clef, extendedRange: Bool) -> [StaffNote] {
        (extendedRange ? extendedPositions : standardPositions).map { StaffNote(clef: clef, position: $0) }
    }

    /// A random note from `pool`, different from `excluded` unless `pool` holds nothing else.
    static func random(
        from pool: [StaffNote],
        excluding excluded: StaffNote? = nil,
        using generator: inout some RandomNumberGenerator
    ) -> StaffNote? {
        let candidates = pool.filter { $0 != excluded }
        return (candidates.isEmpty ? pool : candidates).randomElement(using: &generator)
    }

    static func random(from pool: [StaffNote], excluding excluded: StaffNote? = nil) -> StaffNote? {
        var generator = SystemRandomNumberGenerator()
        return random(from: pool, excluding: excluded, using: &generator)
    }
}
