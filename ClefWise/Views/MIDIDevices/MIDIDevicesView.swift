//
//  MIDIDevicesView.swift
//  ClefWise
//

import SwiftUI

/// The Instrument sheet: Bluetooth status, connected and nearby instruments.
/// Scans while shown; tapping a device connects or disconnects it.
struct MIDIDevicesView: View {
    let viewModel: MIDIDevicesViewModel
    @Environment(\.openURL) private var openURL
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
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

                if !viewModel.connectedDevices.isEmpty {
                    Section("Connected") {
                        deviceRows(viewModel.connectedDevices)
                    }
                }

                Section {
                    if viewModel.nearbyDevices.isEmpty {
                        ContentUnavailableView(
                            viewModel.showsScanningIndicator ? "Searching…" : "No Devices",
                            systemImage: "pianokeys",
                            description: Text(viewModel.emptyStateMessage)
                        )
                    } else {
                        deviceRows(viewModel.nearbyDevices)
                    }
                } header: {
                    HStack {
                        Text("Nearby")
                        Spacer()
                        if viewModel.showsScanningIndicator {
                            ProgressView()
                                .controlSize(.small)
                            Text("Searching")
                        }
                    }
                } footer: {
                    Text("USB and wired MIDI keyboards work automatically, no pairing needed.")
                }
            }
            .navigationTitle("Instrument")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .onAppear { viewModel.onAppear() }
        .onDisappear { viewModel.onDisappear() }
    }

    private func deviceRows(_ devices: [BluetoothMIDIDevice]) -> some View {
        ForEach(devices) { device in
            Button {
                viewModel.didTap(device)
            } label: {
                MIDIDeviceRow(device: device)
            }
            .buttonStyle(.plain)
            .accessibilityHint(device.state.isConnectedOrConnecting ? "Disconnects" : "Connects")
        }
    }

    private func bannerLabel(_ text: String) -> some View {
        Label(text, systemImage: "exclamationmark.triangle.fill")
            .foregroundStyle(Theme.statusWarning)
    }
}

#if DEBUG
/// Starts the view model's stream observation, as the app root does.
private struct InstrumentPreview: View {
    let viewModel: MIDIDevicesViewModel

    var body: some View {
        MIDIDevicesView(viewModel: viewModel)
            .task { await viewModel.observe() }
    }
}

#Preview("Devices") {
    InstrumentPreview(viewModel: MIDIDevicesViewModel(
        bluetoothService: MockBluetoothMIDIService(),
        inputService: MockMIDIInputService()
    ))
}

#Preview("Bluetooth off") {
    InstrumentPreview(viewModel: MIDIDevicesViewModel(
        bluetoothService: MockBluetoothMIDIService(availability: .poweredOff, devices: []),
        inputService: MockMIDIInputService()
    ))
}

#Preview("Bluetooth unauthorized") {
    InstrumentPreview(viewModel: MIDIDevicesViewModel(
        bluetoothService: MockBluetoothMIDIService(availability: .unauthorized, devices: []),
        inputService: MockMIDIInputService()
    ))
}
#endif
