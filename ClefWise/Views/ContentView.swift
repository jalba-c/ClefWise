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

    var body: some View {
        NavigationStack {
            MIDIDevicesView(viewModel: midiDevicesViewModel)
                .safeAreaInset(edge: .bottom) {
                    StaffView(viewModel: staffViewModel)
                        .background(.bar)
                }
        }
    }
}

#Preview {
    let bluetoothService = MockBluetoothMIDIService()
    let inputService = MockMIDIInputService()
    ContentView(
        midiDevicesViewModel: MIDIDevicesViewModel(bluetoothService: bluetoothService, inputService: inputService),
        staffViewModel: StaffViewModel(clef: .treble, bluetoothService: bluetoothService, inputService: inputService)
    )
}
