//
//  ClefWiseApp.swift
//  ClefWise
//
//  Created by Juan Manuel Alba Castillo on 14/12/26.
//

import SwiftUI

@main
struct ClefWiseApp: App {
    @State private var midiDevicesViewModel: MIDIDevicesViewModel
    @State private var staffViewModel: StaffViewModel
    @State private var instrumentOnboarding = InstrumentOnboarding(store: UserDefaultsInstrumentHistoryStore())

    /// Composition root: services are created once and injected into view models.
    init() {
        let bluetoothService = BluetoothMIDIService()
        let inputService = MIDIInputService()
        _midiDevicesViewModel = State(initialValue: MIDIDevicesViewModel(
            bluetoothService: bluetoothService,
            inputService: inputService
        ))
        _staffViewModel = State(initialValue: StaffViewModel(
            settingsStore: UserDefaultsPracticeSettingsStore(),
            bluetoothService: bluetoothService,
            inputService: inputService
        ))
    }

    var body: some Scene {
        WindowGroup {
            ContentView(
                midiDevicesViewModel: midiDevicesViewModel,
                staffViewModel: staffViewModel,
                instrumentOnboarding: instrumentOnboarding
            )
        }
    }
}
