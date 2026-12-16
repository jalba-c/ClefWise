//
//  ClefWiseApp.swift
//  ClefWise
//
//  Created by Juan Manuel Alba Castillo on 14/12/26.
//

import SwiftUI

@main
struct ClefWiseApp: App {
    /// Composition root: services are created once and injected into view models.
    @State private var midiDevicesViewModel = MIDIDevicesViewModel(
        bluetoothService: BluetoothMIDIService(),
        inputService: MIDIInputService()
    )
    @State private var staffViewModel = StaffViewModel(clef: .treble)

    var body: some Scene {
        WindowGroup {
            ContentView(midiDevicesViewModel: midiDevicesViewModel, staffViewModel: staffViewModel)
        }
    }
}
