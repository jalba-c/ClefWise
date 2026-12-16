//
//  StaffView.swift
//  ClefWise
//

import SwiftUI

/// A five-line musical staff showing its clef, with each line labeled by its note letter.
struct StaffView: View {
    var clef: Clef = .treble
    var lineSpacing: CGFloat = 14

    private var linesTopToBottom: [String] { clef.lineNotes.reversed() }

    var body: some View {
        HStack(spacing: 8) {
            VStack(spacing: 0) {
                ForEach(linesTopToBottom.enumerated(), id: \.offset) { _, note in
                    Text(note)
                        .font(.caption.weight(.semibold).monospaced())
                        .foregroundStyle(.secondary)
                        .frame(width: 14, height: lineSpacing)
                }
            }

            VStack(spacing: 0) {
                ForEach(linesTopToBottom.indices, id: \.self) { _ in
                    Rectangle()
                        .fill(.primary)
                        .frame(height: 1)
                        .frame(height: lineSpacing)
                }
            }
            .overlay(alignment: .leading) {
                clefSymbol
            }
        }
        .padding(.horizontal)
        .padding(.top, lineSpacing * 1.5)
        .padding(.bottom, lineSpacing * 1.5)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(clef.name). Lines, bottom to top: \(clef.lineNotes.joined(separator: ", "))")
    }

    private var clefSymbol: some View {
        Text(clef.symbol)
            .font(.system(size: lineSpacing * symbolScale))
            .foregroundStyle(.primary)
            .fixedSize()
            .padding(.leading, 4)
            .offset(y: lineSpacing * symbolOffset)
    }

    /// Glyph size as a multiple of the line spacing.
    private var symbolScale: CGFloat {
        switch clef {
        case .treble: 5
        case .bass: 3
        }
    }

    /// Vertical nudge, in line spacings, so the G clef's curl wraps the G line
    /// and the F clef's dots surround the F line.
    private var symbolOffset: CGFloat {
        switch clef {
        case .treble: 0.2
        case .bass: -0.3
        }
    }
}

#Preview("Treble") {
    StaffView(clef: .treble)
}

#Preview("Bass") {
    StaffView(clef: .bass)
}
