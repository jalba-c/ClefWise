//
//  ClefPicker.swift
//  ClefWise
//

import SwiftUI

/// A segmented Treble/Bass switch. Choosing a clef starts a new set at once.
struct ClefPicker: View {
    let viewModel: StaffViewModel

    var body: some View {
        Picker("Clef", selection: Binding(get: { viewModel.clef }, set: viewModel.setClef)) {
            ForEach(Clef.allCases, id: \.self) { clef in
                Text(clef.title)
                    .accessibilityLabel(clef.name)
                    .tag(clef)
            }
        }
        .pickerStyle(.segmented)
        .fixedSize()
    }
}

#if DEBUG
#Preview {
    ClefPicker(viewModel: StaffViewModel(
        settingsStore: MockPracticeSettingsStore(),
        bluetoothService: MockBluetoothMIDIService(),
        inputService: MockMIDIInputService()
    ))
}
#endif
