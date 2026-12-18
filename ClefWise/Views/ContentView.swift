//
//  ContentView.swift
//  ClefWise
//
//  Created by Juan Manuel Alba Castillo on 14/12/26.
//

import SwiftUI

struct ContentView: View {
    let midiDevicesViewModel: MIDIDevicesViewModel
    let staffViewModel: StaffViewModel

    @State private var showsNotePicker = false

    var body: some View {
        NavigationStack {
            MIDIDevicesView(viewModel: midiDevicesViewModel)
                .safeAreaInset(edge: .bottom) {
                    StaffView(viewModel: staffViewModel)
                        .background(.bar)
                }
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Notes", systemImage: "music.note.list") {
                            showsNotePicker = true
                        }
                    }
                    ToolbarItem(placement: .principal) {
                        ClefPicker(viewModel: staffViewModel)
                    }
                }
                .sheet(isPresented: $showsNotePicker) {
                    NotePickerView(viewModel: staffViewModel)
                }
        }
    }
}

#Preview {
    let bluetoothService = MockBluetoothMIDIService()
    let inputService = MockMIDIInputService()
    ContentView(
        midiDevicesViewModel: MIDIDevicesViewModel(bluetoothService: bluetoothService, inputService: inputService),
        staffViewModel: StaffViewModel(
            settingsStore: MockPracticeSettingsStore(),
            bluetoothService: bluetoothService,
            inputService: inputService
        )
    )
}
