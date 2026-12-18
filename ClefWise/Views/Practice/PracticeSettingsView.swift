//
//  PracticeSettingsView.swift
//  ClefWise
//

import SwiftUI

/// Practice settings: clef, note names, range and the letters the set draws from.
/// Edits a draft and applies it on Done; Cancel discards it.
struct PracticeSettingsView: View {
    let viewModel: StaffViewModel

    @Environment(\.dismiss) private var dismiss
    @State private var draft: PracticeSettings

    init(viewModel: StaffViewModel) {
        self.viewModel = viewModel
        _draft = State(initialValue: viewModel.settings)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Clef") {
                    Picker("Clef", selection: $draft.clef) {
                        ForEach(Clef.allCases, id: \.self) { clef in
                            Text(clef.title)
                                .accessibilityLabel(clef.name)
                                .tag(clef)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                }

                Section("Note names") {
                    Picker("Note names", selection: $draft.notation) {
                        ForEach(NoteNotation.allCases, id: \.self) { notation in
                            Text(notation.title).tag(notation)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                }

                Section {
                    Toggle("Two ledger lines", isOn: $draft.usesExtendedRange)
                } header: {
                    Text("Range")
                } footer: {
                    Text(rangeFooter)
                }

                Section {
                    LetterGrid(letters: $draft.letters, notation: draft.notation)
                } header: {
                    HStack {
                        Text("Notes to practice")
                        Spacer()
                        Button("Select all") { draft.letters = Set(StaffNote.letters) }
                            .disabled(draft.letters.isSuperset(of: StaffNote.letters))
                    }
                } footer: {
                    Text(draft.letters.isEmpty
                         ? "Choose at least one note."
                         : "Every octave of the chosen notes is used. Changing clef, range or notes starts a new set.")
                }
            }
            .navigationTitle("Practice settings")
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

    /// Both ranges for the draft clef, such as "C4 to B5 now · A3 to C6 when on".
    private var rangeFooter: String {
        let standard = rangeDescription(extended: false)
        let extended = rangeDescription(extended: true)
        return draft.usesExtendedRange
            ? "\(extended) now · \(standard) when off"
            : "\(standard) now · \(extended) when on"
    }

    /// Lowest to highest note of a range for the draft clef, in the draft notation, such as "C4 to B5".
    private func rangeDescription(extended: Bool) -> String {
        let notes = StaffNote.all(clef: draft.clef, extendedRange: extended)
        guard let low = notes.first, let high = notes.last else { return "" }
        return "\(low.name(in: draft.notation)) to \(high.name(in: draft.notation))"
    }
}

/// A 4-column grid of letter toggles; a selected letter is filled.
private struct LetterGrid: View {
    @Binding var letters: Set<String>
    let notation: NoteNotation

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4)) {
            ForEach(StaffNote.letters, id: \.self) { letter in
                LetterToggle(
                    title: notation.name(forLetter: letter),
                    isSelected: letters.contains(letter)
                ) {
                    if letters.contains(letter) {
                        letters.remove(letter)
                    } else {
                        letters.insert(letter)
                    }
                }
            }
        }
        .padding(.vertical)
    }
}

private struct LetterToggle: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        let button = Button(action: action) {
            Text(title)
                .font(.body.monospaced())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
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
    PracticeSettingsView(viewModel: StaffViewModel(
        settingsStore: MockPracticeSettingsStore(),
        bluetoothService: MockBluetoothMIDIService(),
        inputService: MockMIDIInputService()
    ))
}
