//
//  PracticeSettingsView.swift
//  ClefWise
//

import SwiftUI

/// Practice settings: clef, note names, range and the letters the set draws from.
/// Edits a draft (`PracticeSettingsEditor`) and applies it on Done; Cancel discards it.
struct PracticeSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var editor: PracticeSettingsEditor

    init(viewModel: StaffViewModel) {
        _editor = State(initialValue: PracticeSettingsEditor(settings: viewModel.settings, onSave: viewModel.apply))
    }

    var body: some View {
        NavigationStack {
            @Bindable var editor = editor
            Form {
                Section("Clef") {
                    Picker("Clef", selection: $editor.draft.clef) {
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
                    Picker("Note names", selection: $editor.draft.notation) {
                        ForEach(NoteNotation.allCases, id: \.self) { notation in
                            Text(notation.title).tag(notation)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                }

                Section {
                    Toggle("Two ledger lines", isOn: $editor.draft.usesExtendedRange)
                } header: {
                    Text("Range")
                } footer: {
                    Text(editor.draft.rangeFooter)
                }

                Section {
                    LetterGrid(editor: editor)
                } header: {
                    HStack {
                        Text("Notes to practice")
                        Spacer()
                        Button("Select all", action: editor.selectAllLetters)
                            .disabled(editor.allLettersSelected)
                    }
                } footer: {
                    Text(editor.lettersFooter)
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
                        editor.save()
                        dismiss()
                    }
                    .disabled(!editor.canSave)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

/// A 4-column grid of letter toggles; a selected letter is filled.
private struct LetterGrid: View {
    let editor: PracticeSettingsEditor

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4)) {
            ForEach(StaffNote.letters, id: \.self) { letter in
                LetterToggle(
                    title: editor.draft.notation.name(forLetter: letter),
                    isSelected: editor.isSelected(letter)
                ) {
                    editor.toggle(letter)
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

#if DEBUG
#Preview {
    PracticeSettingsView(viewModel: StaffViewModel(
        settingsStore: MockPracticeSettingsStore(),
        bluetoothService: MockBluetoothMIDIService(),
        inputService: MockMIDIInputService()
    ))
}
#endif
