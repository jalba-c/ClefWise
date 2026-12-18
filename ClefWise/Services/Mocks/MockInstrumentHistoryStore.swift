//
//  MockInstrumentHistoryStore.swift
//  ClefWise
//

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
