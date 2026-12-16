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

    /// Positions a random note can take: the staff plus two ledger lines on each side.
    static let positions = -4...12

    private static let letters = ["C", "D", "E", "F", "G", "A", "B"]

    private var diatonicIndex: Int { clef.bottomLineDiatonicIndex + position }

    var letter: String { Self.letters[diatonicIndex % 7] }
    var octave: Int { diatonicIndex / 7 }
    /// Scientific pitch name, such as "G4".
    var name: String { "\(letter)\(octave)" }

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
