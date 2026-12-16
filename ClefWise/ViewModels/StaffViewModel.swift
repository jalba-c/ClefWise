//
//  StaffViewModel.swift
//  ClefWise
//

import Observation
import SwiftUI

/// Holds the target note shown on the staff, picks new random ones,
/// and shows each key played on a MIDI controller as correct or incorrect.
@Observable
final class StaffViewModel {
    /// A key played on a MIDI controller, shown on the staff for a short time.
    struct PlayedNote: Equatable {
        let note: StaffNote
        let isCorrect: Bool
    }

    let clef: Clef
    private(set) var currentNote: StaffNote
    private(set) var playedNote: PlayedNote?

    @ObservationIgnored private let bluetoothService: BluetoothMIDIServiceProtocol
    @ObservationIgnored private let inputService: MIDIInputServiceProtocol
    @ObservationIgnored private let feedbackDuration: Duration
    @ObservationIgnored private var feedbackTask: Task<Void, Never>?
    /// Set once the target was played, so a new target appears when the feedback ends.
    @ObservationIgnored private var advanceAfterFeedback = false

    init(
        clef: Clef,
        bluetoothService: BluetoothMIDIServiceProtocol,
        inputService: MIDIInputServiceProtocol,
        feedbackDuration: Duration = .seconds(2)
    ) {
        self.clef = clef
        self.currentNote = StaffNote.random(clef: clef)
        self.bluetoothService = bluetoothService
        self.inputService = inputService
        self.feedbackDuration = feedbackDuration
    }

    /// Replaces the target with a different random note and clears any played note.
    func nextNote() {
        feedbackTask?.cancel()
        feedbackTask = nil
        advanceAfterFeedback = false
        playedNote = nil
        currentNote = StaffNote.random(clef: clef, excluding: currentNote)
    }

    /// Listens for keys from Bluetooth and wired MIDI sources until the calling task is cancelled.
    func observeMIDI() async {
        await withTaskGroup(of: Void.self) { group in
            for stream in [bluetoothService.messages, inputService.messages] {
                group.addTask { @MainActor [weak self] in
                    for await message in stream {
                        if case let .noteOn(_, note, _) = message {
                            self?.handleNoteOn(note)
                        }
                    }
                }
            }
        }
    }

    /// Shows a played key in green if it is the target, red otherwise, and hides it after `feedbackDuration`.
    /// Black keys are ignored.
    func handleNoteOn(_ midiNote: UInt8) {
        guard let note = StaffNote(clef: clef, midiNote: midiNote) else { return }
        let isCorrect = note == currentNote
        advanceAfterFeedback = advanceAfterFeedback || isCorrect
        playedNote = PlayedNote(note: note, isCorrect: isCorrect)

        feedbackTask?.cancel()
        feedbackTask = Task { [weak self, feedbackDuration] in
            try? await Task.sleep(for: feedbackDuration)
            guard !Task.isCancelled, let self else { return }
            withAnimation {
                if self.advanceAfterFeedback {
                    self.nextNote()
                } else {
                    self.playedNote = nil
                }
            }
        }
    }
}
