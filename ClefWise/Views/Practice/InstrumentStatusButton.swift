//
//  InstrumentStatusButton.swift
//  ClefWise
//

import SwiftUI

/// Toolbar button showing the connected instrument's name with a filled dot,
/// or "No instrument" with an empty dot. Opens the Instrument sheet.
struct InstrumentStatusButton: View {
    /// The connected instrument's name, or nil when none is connected.
    let deviceName: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            // An HStack rather than a Label: toolbars show a Label's icon only.
            HStack {
                Image(systemName: deviceName == nil ? "circle" : "circle.fill")
                    .imageScale(.small)
                Text(deviceName ?? "No instrument")
                    .lineLimit(1)
            }
        }
        .accessibilityLabel(deviceName.map { "Instrument: \($0), connected" } ?? "No instrument connected")
        .accessibilityHint("Opens instrument settings")
    }
}

#Preview {
    NavigationStack {
        Text("Practice")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    InstrumentStatusButton(deviceName: nil) {}
                }
                ToolbarItem(placement: .topBarTrailing) {
                    InstrumentStatusButton(deviceName: "Roland FP-30X") {}
                }
            }
    }
}
