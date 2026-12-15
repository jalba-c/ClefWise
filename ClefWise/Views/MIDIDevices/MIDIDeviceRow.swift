//
//  MIDIDeviceRow.swift
//  ClefWise
//

import SwiftUI

struct MIDIDeviceRow: View {
    let device: BluetoothMIDIDevice

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "pianokeys")
                .font(.title3)
                .foregroundStyle(device.state == .connected ? Color.accentColor : .secondary)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 2) {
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
                    .foregroundStyle(.secondary)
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
        case .connected: .green
        case .failed: .red
        case .connecting, .disconnected: .secondary
        }
    }

    /// Maps -100…-40 dBm to 0…1.
    private func signalStrength(_ rssi: Int) -> Double {
        min(max(Double(rssi + 100) / 60, 0), 1)
    }
}

#Preview {
    List(MockBluetoothMIDIService.sampleDevices) { MIDIDeviceRow(device: $0) }
}
