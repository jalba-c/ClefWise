//
//  ContentView.swift
//  ClefWise
//
//  Created by Juan Manuel Alba Castillo on 14/12/26.
//

import SwiftUI

/// The app's one screen: practice, with Practice settings and Instrument as sheets.
struct ContentView: View {
    let midiDevicesViewModel: MIDIDevicesViewModel
    let staffViewModel: StaffViewModel
    let instrumentOnboarding: InstrumentOnboarding

    /// The sheet on screen, if any.
    enum ActiveSheet: Identifiable {
        case settings
        case instrument

        var id: Self { self }
    }

    @State private var activeSheet: ActiveSheet?

    private var connectedDeviceName: String? { midiDevicesViewModel.connectedDevice?.name }

    var body: some View {
        NavigationStack {
            PracticeView(
                viewModel: staffViewModel,
                isInstrumentConnected: connectedDeviceName != nil,
                openSettings: { activeSheet = .settings },
                openInstrument: { activeSheet = .instrument }
            )
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Settings", systemImage: "slider.horizontal.3") {
                        activeSheet = .settings
                    }
                }
                ToolbarItem(placement: .principal) {
                    ClefPicker(viewModel: staffViewModel)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    InstrumentStatusButton(deviceName: connectedDeviceName) {
                        activeSheet = .instrument
                    }
                }
            }
        }
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .settings: PracticeSettingsView(viewModel: staffViewModel)
            case .instrument: MIDIDevicesView(viewModel: midiDevicesViewModel)
            }
        }
        .task { await midiDevicesViewModel.observe() }
        .onAppear {
            if activeSheet == nil,
               instrumentOnboarding.shouldPromptOnLaunch(isInstrumentConnected: connectedDeviceName != nil) {
                activeSheet = .instrument
            }
        }
        .onChange(of: connectedDeviceName != nil) { _, isConnected in
            instrumentOnboarding.connectionChanged(isConnected: isConnected)
        }
    }
}

#if DEBUG
#Preview {
    let bluetoothService = MockBluetoothMIDIService()
    let inputService = MockMIDIInputService()
    ContentView(
        midiDevicesViewModel: MIDIDevicesViewModel(bluetoothService: bluetoothService, inputService: inputService),
        staffViewModel: StaffViewModel(
            settingsStore: MockPracticeSettingsStore(),
            bluetoothService: bluetoothService,
            inputService: inputService
        ),
        instrumentOnboarding: InstrumentOnboarding(store: MockInstrumentHistoryStore())
    )
}
#endif
