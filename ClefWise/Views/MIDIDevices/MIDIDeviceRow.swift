//
//  MIDIDeviceRow.swift
//  ClefWise
//

import SwiftUI

struct MIDIDeviceRow: View {
    let device: BluetoothMIDIDevice

    var body: some View {
        HStack {
            Image(systemName: "pianokeys")
                .font(.title3)
                .foregroundStyle(device.state == .connected ? Color.accentColor : Theme.statusNeutral)
                .accessibilityHidden(true)

            VStack(alignment: .leading) {
                Text(device.name)
                    .font(.body)
                Text(statusText)
                    .font(.caption)
                    .foregroundStyle(statusColor)
                    .lineLimit(2)
            }

            Spacer()

            if device.state == .connecting {
                ProgressView()
            } else if let rssi = device.rssi {
                Image(systemName: "wifi", variableValue: signalStrength(rssi))
                    .foregroundStyle(Theme.statusNeutral)
                    .accessibilityLabel("Signal \(rssi) dBm")
            }
        }
        .contentShape(Rectangle())
    }

    private var statusText: String {
        switch device.state {
        case .connected: "Connected"
        case .connecting: "Connecting…"
        case .disconnected: "Not connected"
        case let .failed(reason): "Failed: \(reason)"
        }
    }

    private var statusColor: Color {
        switch device.state {
        case .connected: Theme.statusConnected
        case .failed: Theme.statusFailed
        case .connecting, .disconnected: Theme.statusNeutral
        }
    }

    /// Maps -100…-40 dBm to 0…1.
    private func signalStrength(_ rssi: Int) -> Double {
        min(max(Double(rssi + 100) / 60, 0), 1)
    }
}

#if DEBUG
#Preview {
    List(MockBluetoothMIDIService.sampleDevices) { MIDIDeviceRow(device: $0) }
}
#endif
