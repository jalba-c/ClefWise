//
//  StaffView.swift
//  ClefWise
//

import SwiftUI

/// A five-line musical staff showing its clef and a note, with each line labeled by its note letter.
/// Tapping the staff shows a new random note.
struct StaffView: View {
    let viewModel: StaffViewModel
    var lineSpacing: CGFloat = 14

    private var clef: Clef { viewModel.clef }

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
            .overlay(alignment: .topLeading) {
                noteSymbol
            }
        }
        .padding(.horizontal)
        .padding(.top, lineSpacing * 2.5)
        .padding(.bottom, lineSpacing * 2.5)
        .clipped()
        .contentShape(Rectangle())
        .onTapGesture { viewModel.nextNote() }
        .task { await viewModel.observeMIDI() }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityHint("Shows a new note")
        .accessibilityAddTraits(.isButton)
    }

    private var accessibilityLabel: String {
        var label = "\(clef.name). Lines, bottom to top: \(clef.lineNotes.joined(separator: ", ")). Note: \(viewModel.currentNote.name)"
        if let played = viewModel.playedNote {
            label += ". Played \(played.note.name), \(played.isCorrect ? "correct" : "incorrect")"
        }
        return label
    }

    // MARK: - Note

    private var noteHeadWidth: CGFloat { lineSpacing * 1.3 }

    /// Horizontal center of the note head, clear of the clef.
    private var noteCenterX: CGFloat { lineSpacing * 5 }

    /// Distance from the top of the lines to a staff position's center.
    /// Each line sits in the middle of a `lineSpacing`-tall cell, and positions are half a spacing apart.
    private func y(forPosition position: Int) -> CGFloat {
        lineSpacing / 2 + CGFloat(8 - position) * lineSpacing / 2
    }

    private var noteSymbol: some View {
        ZStack(alignment: .topLeading) {
            // A correct key sits exactly on the target, so it shows as the target turning light gray.
            let isCorrect = viewModel.playedNote?.isCorrect == true
            noteHead(
                viewModel.currentNote,
                color: isCorrect ? Color(uiColor: .systemGray3) : .primary,
                centerX: noteCenterX
            )

            if let played = viewModel.playedNote, !played.isCorrect {
                noteHead(played.note, color: .primary, centerX: noteCenterX)
                    .transition(.opacity)
            }
        }
        .animation(.easeOut, value: viewModel.playedNote)
    }

    /// A note head with any ledger lines it needs, centered at `centerX`.
    private func noteHead(_ note: StaffNote, color: Color, centerX: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach(note.ledgerLinePositions, id: \.self) { position in
                Rectangle()
                    .fill(.primary)
                    .frame(width: noteHeadWidth * 2, height: 1)
                    .offset(x: centerX - noteHeadWidth, y: y(forPosition: position) - 0.5)
            }

            Ellipse()
                .fill(color)
                .frame(width: noteHeadWidth, height: lineSpacing)
                .rotationEffect(.degrees(-20))
                .offset(x: centerX - noteHeadWidth / 2, y: y(forPosition: note.position) - lineSpacing / 2)
        }
    }

    // MARK: - Clef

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

private func previewViewModel(
    clef: Clef,
    inputService: MIDIInputServiceProtocol = MockMIDIInputService()
) -> StaffViewModel {
    StaffViewModel(clef: clef, bluetoothService: MockBluetoothMIDIService(), inputService: inputService)
}

#Preview("Treble") {
    StaffView(viewModel: previewViewModel(clef: .treble))
}

#Preview("Bass") {
    StaffView(viewModel: previewViewModel(clef: .bass))
}

#Preview("Played notes") {
    @Previewable @State var inputService = MockMIDIInputService()
    @Previewable @State var viewModel: StaffViewModel?

    VStack {
        if let viewModel {
            StaffView(viewModel: viewModel)
        }
    }
    .task {
        let model = previewViewModel(clef: .treble, inputService: inputService)
        viewModel = model
        // A wrong key (a second black note), then the target (turns light gray), which brings a new target.
        try? await Task.sleep(for: .seconds(1))
        inputService.send(.noteOn(channel: 0, note: UInt8(model.currentNote.midiNote == 60 ? 62 : 60), velocity: 96))
        try? await Task.sleep(for: .seconds(3))
        inputService.send(.noteOn(channel: 0, note: UInt8(model.currentNote.midiNote), velocity: 96))
    }
}
