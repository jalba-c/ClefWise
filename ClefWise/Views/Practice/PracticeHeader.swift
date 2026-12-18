//
//  PracticeHeader.swift
//  ClefWise
//

import SwiftUI

/// Progress through the current set: "Note 3 of 20", a progress bar and the correct count.
struct PracticeHeader: View {
    let viewModel: StaffViewModel

    private var total: Int { viewModel.notes.count }

    private var title: String {
        viewModel.isComplete ? "Set complete" : "Note \(viewModel.currentIndex + 1) of \(total)"
    }

    var body: some View {
        VStack(alignment: .leading) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    titleText
                    Spacer()
                    correctText
                }
                VStack(alignment: .leading) {
                    titleText
                    correctText
                }
            }
            ProgressView(value: Double(viewModel.correctCount), total: Double(max(total, 1)))
                .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }

    private var titleText: some View {
        Text(title)
            .font(.title2.bold())
    }

    private var correctText: some View {
        Text("\(viewModel.correctCount) correct")
            .foregroundStyle(.secondary)
    }
}

#if DEBUG
#Preview {
    PracticeHeader(viewModel: StaffViewModel(
        settingsStore: MockPracticeSettingsStore(),
        bluetoothService: MockBluetoothMIDIService(),
        inputService: MockMIDIInputService()
    ))
    .padding()
}
#endif
