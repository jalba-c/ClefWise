//
//  StaffView.swift
//  ClefWise
//

import SwiftUI

/// A five-line musical staff with its clef and a scrolling row of notes to play in order,
/// with each line labeled by its note letter. The line spacing follows the available width.
struct StaffView: View {
    let viewModel: StaffViewModel
    /// The largest line spacing allowed, such as to keep the staff within a short landscape screen.
    var maxLineSpacing: CGFloat = 36

    @State private var lineSpacing: CGFloat = StaffView.minimumLineSpacing
    @State private var scrollPosition = ScrollPosition(idType: Int.self)

    static let minimumLineSpacing: CGFloat = 14

    /// Line spacing for a staff `width` wide: about width / 18, clamped to 14…`limit` (at most 36).
    static func lineSpacing(forWidth width: CGFloat, limit: CGFloat) -> CGFloat {
        let upper = max(minimumLineSpacing, min(limit, 36))
        return min(max(width / 18, minimumLineSpacing), upper)
    }

    private var clef: Clef { viewModel.clef }

    private var linesTopToBottom: [String] { clef.lineNotes.reversed() }

    var body: some View {
        HStack {
            VStack(spacing: 0) {
                ForEach(linesTopToBottom.enumerated(), id: \.offset) { _, letter in
                    Text(viewModel.notation.name(forLetter: letter))
                        .font(.system(size: lineSpacing * 0.6, weight: .semibold, design: .monospaced))
                        .foregroundStyle(Theme.lineLabel)
                        .frame(minWidth: lineSpacing)
                        .frame(height: lineSpacing)
                }
            }
            .padding(.top, staffTop)
            .padding(.bottom, staffBottom)

            ZStack(alignment: .topLeading) {
                VStack(spacing: 0) {
                    ForEach(linesTopToBottom.indices, id: \.self) { _ in
                        Rectangle()
                            .fill(Theme.staffInk)
                            .frame(height: 1)
                            .frame(height: lineSpacing)
                    }
                }
                .overlay(alignment: .leading) {
                    clefSymbol
                }
                .padding(.top, staffTop)
                .padding(.bottom, staffBottom)

                notesRow
                    .padding(.leading, clefWidth)
            }
        }
        .frame(maxWidth: .infinity)
        .onGeometryChange(for: CGFloat.self) { proxy in
            Self.lineSpacing(forWidth: proxy.size.width, limit: maxLineSpacing)
        } action: { spacing in
            lineSpacing = spacing
        }
        .task { await viewModel.observeMIDI() }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
    }

    private var accessibilityLabel: String {
        let notation = viewModel.notation
        let lineNames = clef.lineNotes.map(notation.name(forLetter:)).joined(separator: ", ")
        var label = "\(clef.name). Lines, bottom to top: \(lineNames)."
        if let current = viewModel.currentNote {
            label += " Note \(viewModel.currentIndex + 1) of \(viewModel.notes.count): \(current.name(in: notation))."
        } else {
            label += " All notes played."
        }
        if let wrong = viewModel.wrongNote {
            label += " Played \(wrong.name(in: notation)), incorrect."
        }
        return label
    }

    // MARK: - Layout

    /// Room above the top line for notes on up to two ledger lines.
    private var staffTop: CGFloat { lineSpacing * 2.5 }
    /// Room below the bottom line for two ledger lines and the next-note marker.
    private var staffBottom: CGFloat { lineSpacing * 3.5 }
    private var staffHeight: CGFloat { staffTop + lineSpacing * 5 + staffBottom }
    /// Space kept for the clef before the first note.
    private var clefWidth: CGFloat { lineSpacing * 3.5 }
    private var columnWidth: CGFloat { lineSpacing * 3 }
    private var noteHeadWidth: CGFloat { lineSpacing * 1.3 }

    /// Distance from the top of the view to a staff position's center.
    /// Each line sits in the middle of a `lineSpacing`-tall cell, and positions are half a spacing apart.
    private func y(forPosition position: Int) -> CGFloat {
        staffTop + lineSpacing / 2 + CGFloat(8 - position) * lineSpacing / 2
    }

    // MARK: - Notes

    private var notesRow: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 0) {
                ForEach(viewModel.notes.indices, id: \.self) { index in
                    noteColumn(at: index)
                }
            }
            .scrollTargetLayout()
        }
        .scrollPosition($scrollPosition)
        .scrollIndicators(.hidden)
        .frame(height: staffHeight)
        .onChange(of: viewModel.currentIndex) { _, index in
            withAnimation { scrollPosition.scrollTo(id: index, anchor: UnitPoint(x: 0.25, y: 0.5)) }
        }
        .onChange(of: viewModel.notes) {
            scrollPosition.scrollTo(edge: .leading)
        }
        .animation(.easeOut, value: viewModel.wrongNote)
        .animation(.easeOut, value: viewModel.currentIndex)
    }

    private func noteColumn(at index: Int) -> some View {
        let isDone = index < viewModel.currentIndex
        let isCurrent = index == viewModel.currentIndex
        let centerX = columnWidth / 2
        return ZStack(alignment: .topLeading) {
            if isCurrent {
                RoundedRectangle(cornerRadius: lineSpacing / 2)
                    .fill(Theme.currentColumnTint)
                    .frame(width: columnWidth * 0.8, height: staffHeight - lineSpacing)
                    .offset(x: columnWidth * 0.1, y: lineSpacing / 2)
            }

            ledgerLines(for: viewModel.notes[index], centerX: centerX)
            filledHead(
                viewModel.notes[index],
                style: isDone ? Theme.doneNote : Theme.upcomingNote,
                centerX: centerX
            )

            if isCurrent, let wrong = viewModel.wrongNote {
                wrongHead(wrong, centerX: centerX)
                    .transition(.opacity)
            }

            if isCurrent {
                Image(systemName: "arrowtriangle.up.fill")
                    .font(.system(size: lineSpacing * 0.6))
                    .foregroundStyle(Theme.currentMarker)
                    .frame(width: columnWidth)
                    .offset(y: staffHeight - lineSpacing * 1.4)
            }
        }
        .frame(width: columnWidth, height: staffHeight, alignment: .topLeading)
    }

    /// The ledger lines a note needs, centered at `centerX`.
    private func ledgerLines(for note: StaffNote, centerX: CGFloat) -> some View {
        ForEach(note.ledgerLinePositions, id: \.self) { position in
            Rectangle()
                .fill(Theme.staffInk)
                .frame(width: noteHeadWidth * 2, height: 1)
                .offset(x: centerX - noteHeadWidth, y: y(forPosition: position) - 0.5)
        }
    }

    private func filledHead(_ note: StaffNote, style: some ShapeStyle, centerX: CGFloat) -> some View {
        Ellipse()
            .fill(style)
            .frame(width: noteHeadWidth, height: lineSpacing)
            .rotationEffect(.degrees(-20))
            .offset(x: centerX - noteHeadWidth / 2, y: y(forPosition: note.position) - lineSpacing / 2)
    }

    /// The wrong key: a dashed, hollow head with its ledger lines and a "✕" mark,
    /// so it reads as wrong without relying on color.
    private func wrongHead(_ note: StaffNote, centerX: CGFloat) -> some View {
        let headY = y(forPosition: note.position)
        return ZStack(alignment: .topLeading) {
            ledgerLines(for: note, centerX: centerX)
            Ellipse()
                .stroke(Theme.wrongNote, style: Theme.wrongNoteStroke(lineSpacing: lineSpacing))
                .frame(width: noteHeadWidth, height: lineSpacing)
                .rotationEffect(.degrees(-20))
                .offset(x: centerX - noteHeadWidth / 2, y: headY - lineSpacing / 2)
            Image(systemName: "xmark")
                .font(.system(size: lineSpacing * 0.55, weight: .bold))
                .foregroundStyle(Theme.wrongNote)
                .offset(x: centerX + noteHeadWidth * 0.6, y: headY - lineSpacing * 1.2)
        }
    }

    // MARK: - Clef

    private var clefSymbol: some View {
        Text(clef.symbol)
            .font(.system(size: lineSpacing * symbolScale))
            .foregroundStyle(Theme.staffInk)
            .fixedSize()
            .padding(.leading, lineSpacing * 0.3)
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
        case .bass: -0.7
        }
    }
}

#if DEBUG
private func previewViewModel(
    clef: Clef,
    inputService: MIDIInputServiceProtocol = MockMIDIInputService()
) -> StaffViewModel {
    var settings = PracticeSettings.standard
    settings.clef = clef
    return StaffViewModel(
        settingsStore: MockPracticeSettingsStore(settings: settings),
        bluetoothService: MockBluetoothMIDIService(),
        inputService: inputService
    )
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
        func play(_ note: StaffNote) {
            inputService.send(.noteOn(channel: 0, note: UInt8(note.midiNote), velocity: 96))
        }
        // The first note (turns faded), a wrong key (dashed for 2 s), then the second note.
        try? await Task.sleep(for: .seconds(1))
        play(model.notes[0])
        try? await Task.sleep(for: .seconds(1))
        play(StaffNote(clef: .treble, position: model.notes[1].position == 0 ? 2 : 0))
        try? await Task.sleep(for: .seconds(3))
        play(model.notes[1])
    }
}
#endif
