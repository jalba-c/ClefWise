//
//  PracticeView.swift
//  ClefWise
//

import SwiftUI

/// The practice screen: progress header, staff card, hint, settings summary and New set.
struct PracticeView: View {
    let viewModel: StaffViewModel
    let isInstrumentConnected: Bool
    let openSettings: () -> Void
    let openInstrument: () -> Void

    /// The scroll view's visible height: the content fills it, and the staff stays within
    /// about half of it, such as on a phone in landscape.
    @State private var visibleHeight: CGFloat = 0

    /// The staff is 11 line spacings tall; keep it to about 45% of the visible height.
    private var maxLineSpacing: CGFloat {
        visibleHeight > 0 ? visibleHeight * 0.45 / 11 : 36
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                PracticeHeader(viewModel: viewModel)

                StaffView(viewModel: viewModel, maxLineSpacing: maxLineSpacing)
                    .padding()
                    .background(.background.secondary, in: .rect(cornerRadius: Theme.cardCornerRadius))
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.cardCornerRadius)
                            .strokeBorder(.separator)
                    }

                PracticeHint(isInstrumentConnected: isInstrumentConnected, openInstrument: openInstrument)
                    .frame(maxWidth: .infinity)

                Spacer(minLength: 0)

                SettingsSummaryRow(settings: viewModel.settings, action: openSettings)

                Button(action: viewModel.newSet) {
                    Text("New set")
                        .bold()
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
            .padding()
            .frame(minHeight: visibleHeight, alignment: .top)
        }
        .scrollBounceBehavior(.basedOnSize)
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.height
        } action: { height in
            visibleHeight = height
        }
    }
}

/// The line under the staff: what to do, or a button to connect an instrument.
private struct PracticeHint: View {
    let isInstrumentConnected: Bool
    let openInstrument: () -> Void

    var body: some View {
        if isInstrumentConnected {
            Text("Play the note above the arrow.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        } else {
            Button("Connect an instrument to start", systemImage: "pianokeys", action: openInstrument)
        }
    }
}

#if DEBUG
#Preview("Connected") {
    NavigationStack {
        PracticeView(
            viewModel: StaffViewModel(
                settingsStore: MockPracticeSettingsStore(),
                bluetoothService: MockBluetoothMIDIService(),
                inputService: MockMIDIInputService()
            ),
            isInstrumentConnected: true,
            openSettings: {},
            openInstrument: {}
        )
    }
}

#Preview("No instrument") {
    NavigationStack {
        PracticeView(
            viewModel: StaffViewModel(
                settingsStore: MockPracticeSettingsStore(),
                bluetoothService: MockBluetoothMIDIService(),
                inputService: MockMIDIInputService()
            ),
            isInstrumentConnected: false,
            openSettings: {},
            openInstrument: {}
        )
    }
}
#endif
