//
//  ContentView.swift
//  ClefWise
//
//  Created by Juan Manuel Alba Castillo on 14/12/26.
//

import SwiftUI

struct ContentView: View {
    let midiDevicesViewModel: MIDIDevicesViewModel

    var body: some View {
        NavigationStack {
            MIDIDevicesView(viewModel: midiDevicesViewModel)
        }
    }
}

#Preview {
    ContentView(midiDevicesViewModel: MIDIDevicesViewModel(
        bluetoothService: MockBluetoothMIDIService(),
        inputService: MockMIDIInputService()
    ))
}
