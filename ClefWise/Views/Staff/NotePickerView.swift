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
    @State private var draft: PracticeSettings

    init(viewModel: StaffViewModel) {
        self.viewModel = viewModel
        _draft = State(initialValue: viewModel.settings)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    clefSection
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
                        viewModel.apply(draft)
                        dismiss()
                    }
                    .disabled(draft.letters.isEmpty)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    // MARK: - Sections

    private var clefSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Clef").font(.headline)
            HStack(spacing: 8) {
                ForEach(Clef.allCases, id: \.self) { clef in
                    chip(clef.title, isSelected: draft.clef == clef) {
                        draft.clef = clef
                    }
                    .accessibilityLabel(clef.name)
                }
            }
        }
    }

    private var notationSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Notation").font(.headline)
            HStack(spacing: 8) {
                ForEach(NoteNotation.allCases, id: \.self) { notation in
                    chip(notation.title, isSelected: draft.notation == notation) {
                        draft.notation = notation
                    }
                }
            }
        }
    }

    private var rangeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Toggle("Two ledger lines", isOn: $draft.usesExtendedRange)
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
                Button("Select All") { draft.letters = Set(StaffNote.letters) }
                Button("Clear") { draft.letters = [] }
                    .padding(.leading, 8)
            }

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 56), spacing: 8)], spacing: 8) {
                ForEach(StaffNote.letters, id: \.self) { letter in
                    let isSelected = draft.letters.contains(letter)
                    chip(draft.notation.name(forLetter: letter), isSelected: isSelected) {
                        if isSelected {
                            draft.letters.remove(letter)
                        } else {
                            draft.letters.insert(letter)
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

    /// Lowest to highest note of a range for the draft clef, in the draft notation, such as "C4 to B5".
    private func rangeDescription(extended: Bool) -> String {
        let notes = StaffNote.all(clef: draft.clef, extendedRange: extended)
        guard let low = notes.first, let high = notes.last else { return "" }
        return "\(low.name(in: draft.notation)) to \(high.name(in: draft.notation))"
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
        settingsStore: MockPracticeSettingsStore(),
        bluetoothService: MockBluetoothMIDIService(),
        inputService: MockMIDIInputService()
    ))
}
