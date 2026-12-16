//
//  StaffViewModel.swift
//  ClefWise
//

import Observation
import SwiftUI

/// A sight-reading exercise: a set of random notes to play in order on a MIDI controller.
/// Correctly played notes stay on the staff, marked done; a wrong key is shown briefly.
/// A new set appears once every note is played, or on request.
@Observable
final class StaffViewModel {
    static let noteCount = 20

    let clef: Clef
    private(set) var notes: [StaffNote] = []
    /// Index of the next note to play; notes before it are done.
    private(set) var currentIndex = 0
    /// A wrong key, shown in the current note's column for `feedbackDuration`.
    private(set) var wrongNote: StaffNote?

    /// Letters the set may use, in every octave on the staff; chosen in the note picker.
    private(set) var selectedLetters: Set<String> = Set(StaffNote.letters)
    /// Whether the set may use notes on two ledger lines above and below the staff.
    private(set) var usesExtendedRange = false
    /// How note names are written on the staff labels and in the note picker.
    private(set) var notation: NoteNotation = .letters

    var isComplete: Bool { currentIndex >= notes.count }
    var currentNote: StaffNote? { isComplete ? nil : notes[currentIndex] }

    @ObservationIgnored private let bluetoothService: BluetoothMIDIServiceProtocol
    @ObservationIgnored private let inputService: MIDIInputServiceProtocol
    @ObservationIgnored private let feedbackDuration: Duration
    @ObservationIgnored private let newSetDelay: Duration
    @ObservationIgnored private var feedbackTask: Task<Void, Never>?

    init(
        clef: Clef,
        bluetoothService: BluetoothMIDIServiceProtocol,
        inputService: MIDIInputServiceProtocol,
        feedbackDuration: Duration = .seconds(2),
        newSetDelay: Duration = .seconds(1)
    ) {
        self.clef = clef
        self.bluetoothService = bluetoothService
        self.inputService = inputService
        self.feedbackDuration = feedbackDuration
        self.newSetDelay = newSetDelay
        newSet()
    }

    /// Replaces the notes with a new random set using every octave of `selectedLetters`,
    /// no note repeating back to back unless only one is possible, and starts over.
    func newSet() {
        feedbackTask?.cancel()
        feedbackTask = nil
        wrongNote = nil
        currentIndex = 0

        let pool = StaffNote.all(clef: clef, extendedRange: usesExtendedRange).filter { selectedLetters.contains($0.letter) }
        var set: [StaffNote] = []
        for _ in 0..<Self.noteCount {
            guard let note = StaffNote.random(from: pool, excluding: set.last) else { break }
            set.append(note)
        }
        notes = set
    }

    /// Applies the note picker's choices. A new set starts only if the letters or range changed.
    /// An empty letter selection is ignored.
    func apply(letters: Set<String>, usesExtendedRange: Bool, notation: NoteNotation) {
        guard !letters.isEmpty else { return }
        self.notation = notation
        guard letters != selectedLetters || usesExtendedRange != self.usesExtendedRange else { return }
        selectedLetters = letters
        self.usesExtendedRange = usesExtendedRange
        newSet()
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

    /// Marks the current note done if the key matches it; otherwise shows the key as wrong.
    /// Black keys, and keys while a finished set waits to be replaced, are ignored.
    func handleNoteOn(_ midiNote: UInt8) {
        guard let current = currentNote,
              let note = StaffNote(clef: clef, midiNote: midiNote) else { return }

        feedbackTask?.cancel()

        if note == current {
            wrongNote = nil
            currentIndex += 1
            guard isComplete else { return }
            feedbackTask = Task { [weak self, newSetDelay] in
                try? await Task.sleep(for: newSetDelay)
                guard !Task.isCancelled else { return }
                withAnimation { self?.newSet() }
            }
        } else {
            wrongNote = note
            feedbackTask = Task { [weak self, feedbackDuration] in
                try? await Task.sleep(for: feedbackDuration)
                guard !Task.isCancelled else { return }
                withAnimation { self?.wrongNote = nil }
            }
        }
    }
}
