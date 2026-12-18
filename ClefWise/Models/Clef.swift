//
//  Clef.swift
//  ClefWise
//

/// The clef that sets which notes a staff's lines represent.
enum Clef: String, CaseIterable, Codable {
    /// Treble clef, also called the G clef: its curl wraps the G line.
    case treble
    /// Bass clef, also called the F clef: its dots surround the F line.
    case bass

    static let g = Clef.treble
    static let f = Clef.bass

    /// Note letters for the five staff lines, bottom to top.
    var lineNotes: [String] {
        switch self {
        case .treble: ["E", "G", "B", "D", "F"]
        case .bass: ["G", "B", "D", "F", "A"]
        }
    }

    /// Diatonic index (octave × 7 + letter, C = 0) of the bottom line's note:
    /// E4 for treble, G2 for bass.
    var bottomLineDiatonicIndex: Int {
        switch self {
        case .treble: 4 * 7 + 2
        case .bass: 2 * 7 + 4
        }
    }

    var symbol: String {
        switch self {
        case .treble: "𝄞"
        case .bass: "𝄢"
        }
    }

    /// Short label for choosing the clef, such as in a segmented picker.
    var title: String {
        switch self {
        case .treble: "Treble"
        case .bass: "Bass"
        }
    }

    /// Full name, used for accessibility.
    var name: String {
        switch self {
        case .treble: "Treble clef (G clef)"
        case .bass: "Bass clef (F clef)"
        }
    }
}
