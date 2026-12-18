//
//  MockInstrumentHistoryStore.swift
//  ClefWise
//

// Mocks for previews and tests only: left out of Release builds.
#if DEBUG

/// In-memory instrument history for previews and tests.
final class MockInstrumentHistoryStore: InstrumentHistoryStoring {
    private(set) var hasConnectedInstrument: Bool
    /// How many times `recordConnection()` was called.
    private(set) var recordCount = 0

    init(hasConnectedInstrument: Bool = true) {
        self.hasConnectedInstrument = hasConnectedInstrument
    }

    func recordConnection() {
        hasConnectedInstrument = true
        recordCount += 1
    }
}

#endif
