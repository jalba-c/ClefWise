//
//  NoteNotation.swift
//  ClefWise
//

/// How note names are written: letters (C D E…) or solfège (Do Re Mi…).
enum NoteNotation: String, CaseIterable, Codable {
    case letters
    case solfege

    /// Short label for choosing the notation.
    var title: String {
        switch self {
        case .letters: "C D E"
        case .solfege: "Do Re Mi"
        }
    }

    private static let solfegeNames = ["C": "Do", "D": "Re", "E": "Mi", "F": "Fa", "G": "Sol", "A": "La", "B": "Si"]

    /// The name of a natural note letter ("C"…"B") in this notation.
    func name(forLetter letter: String) -> String {
        switch self {
        case .letters: letter
        case .solfege: Self.solfegeNames[letter] ?? letter
        }
    }
}
