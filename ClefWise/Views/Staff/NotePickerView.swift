//
//  NotePickerView.swift
//  ClefWise
//

import SwiftUI

/// Chooses how note names are written, the note range, and the note letters
/// the staff exercise draws its set from, in every octave.
struct NotePickerView: View {
    let viewModel: StaffViewModel

    @Environment(\.dismiss) private var dismiss
    @State private var draftLetters: Set<String>
    @State private var draftUsesExtendedRange: Bool
    @State private var draftNotation: NoteNotation

    init(viewModel: StaffViewModel) {
        self.viewModel = viewModel
        _draftLetters = State(initialValue: viewModel.selectedLetters)
        _draftUsesExtendedRange = State(initialValue: viewModel.usesExtendedRange)
        _draftNotation = State(initialValue: viewModel.notation)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    notationSection
                    rangeSection
                    lettersSection
                }
                .padding()
            }
            .navigationTitle("Reference Notes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        viewModel.apply(
                            letters: draftLetters,
                            usesExtendedRange: draftUsesExtendedRange,
                            notation: draftNotation
                        )
                        dismiss()
                    }
                    .disabled(draftLetters.isEmpty)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    // MARK: - Sections

    private var notationSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Notation").font(.headline)
            HStack(spacing: 8) {
                ForEach(NoteNotation.allCases, id: \.self) { notation in
                    chip(notation.title, isSelected: draftNotation == notation) {
                        draftNotation = notation
                    }
                }
            }
        }
    }

    private var rangeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Toggle("Two ledger lines", isOn: $draftUsesExtendedRange)
                .font(.headline)
            Text("Off: \(rangeDescription(extended: false)). On: \(rangeDescription(extended: true)).")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    private var lettersSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Notes").font(.headline)
                Spacer()
                Button("Select All") { draftLetters = Set(StaffNote.letters) }
                Button("Clear") { draftLetters = [] }
                    .padding(.leading, 8)
            }

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 56), spacing: 8)], spacing: 8) {
                ForEach(StaffNote.letters, id: \.self) { letter in
                    let isSelected = draftLetters.contains(letter)
                    chip(draftNotation.name(forLetter: letter), isSelected: isSelected) {
                        if isSelected {
                            draftLetters.remove(letter)
                        } else {
                            draftLetters.insert(letter)
                        }
                    }
                }
            }

            Text("Every octave of the chosen notes appears in the set. Choose at least one.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Helpers

    /// Lowest to highest note of a range, in the draft notation, such as "C4 to B5".
    private func rangeDescription(extended: Bool) -> String {
        let notes = StaffNote.all(clef: viewModel.clef, extendedRange: extended)
        guard let low = notes.first, let high = notes.last else { return "" }
        return "\(low.name(in: draftNotation)) to \(high.name(in: draftNotation))"
    }

    @ViewBuilder
    private func chip(_ title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        let button = Button(action: action) {
            Text(title)
                .font(.body.monospaced())
                .frame(maxWidth: .infinity)
        }

        Group {
            if isSelected {
                button.buttonStyle(.borderedProminent)
            } else {
                button.buttonStyle(.bordered)
            }
        }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    NotePickerView(viewModel: StaffViewModel(
        clef: .treble,
        bluetoothService: MockBluetoothMIDIService(),
        inputService: MockMIDIInputService()
    ))
}
