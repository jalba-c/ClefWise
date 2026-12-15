//
//  MIDIDevicesView.swift
//  ClefWise
//

import SwiftUI

struct MIDIDevicesView: View {
    @State var viewModel: MIDIDevicesViewModel
    @Environment(\.openURL) private var openURL

    var body: some View {
        List {
            if let banner = viewModel.bannerMessage {
                Section {
                    if let action = viewModel.bannerAction {
                        Button {
                            switch action {
                            case let .openAppSettings(url): openURL(url)
                            case .enableBluetooth: viewModel.enableBluetooth()
                            }
                        } label: {
                            HStack {
                                bannerLabel(banner)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.footnote.weight(.semibold))
                                    .foregroundStyle(.tertiary)
                            }
                        }
                        .accessibilityHint(action == .enableBluetooth ? "Opens Bluetooth settings" : "Opens Settings")
                    } else {
                        bannerLabel(banner)
                    }
                }
            }

            Section("Devices") {
                if viewModel.devices.isEmpty {
                    ContentUnavailableView(
                        viewModel.showsScanningIndicator ? "Searching…" : "No Devices",
                        systemImage: "pianokeys",
                        description: Text(viewModel.emptyStateMessage)
                    )
                } else {
                    ForEach(viewModel.sortedDevices) { device in
                        Button {
                            viewModel.didTap(device)
                        } label: {
                            MIDIDeviceRow(device: device)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            Section("Last Message") {
                Text(viewModel.lastMessage?.description ?? "Play a note on a connected device")
                    .font(.callout.monospaced())
                    .foregroundStyle(viewModel.lastMessage == nil ? .secondary : .primary)
            }
        }
        .navigationTitle("MIDI Devices")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    viewModel.toggleScanning()
                } label: {
                    if viewModel.showsScanningIndicator {
                        HStack(spacing: 6) {
                            ProgressView()
                            Text("Stop")
                        }
                    } else {
                        Text("Scan")
                    }
                }
                .disabled(!viewModel.canScan)
            }
        }
        .onAppear { viewModel.onAppear() }
        .onDisappear { viewModel.onDisappear() }
    }

    private func bannerLabel(_ text: String) -> some View {
        Label(text, systemImage: "exclamationmark.triangle.fill")
            .foregroundStyle(.orange)
    }
}

#Preview("Devices") {
    NavigationStack {
        MIDIDevicesView(viewModel: MIDIDevicesViewModel(
            bluetoothService: MockBluetoothMIDIService(),
            inputService: MockMIDIInputService()
        ))
    }
}

#Preview("Bluetooth off") {
    NavigationStack {
        MIDIDevicesView(viewModel: MIDIDevicesViewModel(
            bluetoothService: MockBluetoothMIDIService(availability: .poweredOff, devices: []),
            inputService: MockMIDIInputService()
        ))
    }
}

#Preview("Bluetooth unauthorized") {
    NavigationStack {
        MIDIDevicesView(viewModel: MIDIDevicesViewModel(
            bluetoothService: MockBluetoothMIDIService(availability: .unauthorized, devices: []),
            inputService: MockMIDIInputService()
        ))
    }
}
