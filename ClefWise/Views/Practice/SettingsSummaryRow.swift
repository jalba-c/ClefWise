//
//  SettingsSummaryRow.swift
//  ClefWise
//

import SwiftUI

/// The current practice settings in one line, such as "All notes · Standard range · C D E",
/// with Edit to open Practice settings.
struct SettingsSummaryRow: View {
    let settings: PracticeSettings
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(settings.summary)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                Spacer()
                Text("Edit")
                    .foregroundStyle(.tint)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(.fill.tertiary, in: .rect(cornerRadius: Theme.cardCornerRadius))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Practice settings: \(settings.summary)")
        .accessibilityHint("Opens practice settings")
    }
}

#Preview {
    SettingsSummaryRow(settings: .standard) {}
        .padding()
}
