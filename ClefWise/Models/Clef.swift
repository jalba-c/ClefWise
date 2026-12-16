//
//  Clef.swift
//  ClefWise
//

/// The clef that sets which notes a staff's lines represent.
enum Clef {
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

    var symbol: String {
        switch self {
        case .treble: "𝄞"
        case .bass: "𝄢"
        }
    }

    var name: String {
        switch self {
        case .treble: "Treble clef (G clef)"
        case .bass: "Bass clef (F clef)"
        }
    }
}
