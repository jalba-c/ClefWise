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
                .safeAreaInset(edge: .bottom) {
                    StaffView(clef: .treble)
                        .background(.bar)
                }
        }
    }
}

#Preview {
    ContentView(midiDevicesViewModel: MIDIDevicesViewModel(
        bluetoothService: MockBluetoothMIDIService(),
        inputService: MockMIDIInputService()
    ))
}
