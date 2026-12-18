//
//  UserDefaultsInstrumentHistoryStoreTests.swift
//  ClefWiseTests
//

import Foundation
import Testing
@testable import ClefWise

/// Each test uses its own `UserDefaults` suite, removed when the test ends.
@MainActor
final class UserDefaultsInstrumentHistoryStoreTests {
    private let suiteName = "ClefWiseTests.\(UUID().uuidString)"
    private let defaults: UserDefaults

    init() throws {
        defaults = try #require(UserDefaults(suiteName: suiteName))
    }

    deinit {
        UserDefaults().removePersistentDomain(forName: suiteName)
    }

    @Test func startsWithNoConnection() {
        #expect(!UserDefaultsInstrumentHistoryStore(defaults: defaults).hasConnectedInstrument)
    }

    @Test func recordedConnectionIsRemembered() {
        UserDefaultsInstrumentHistoryStore(defaults: defaults).recordConnection()

        #expect(UserDefaultsInstrumentHistoryStore(defaults: defaults).hasConnectedInstrument)
        #expect(defaults.bool(forKey: UserDefaultsInstrumentHistoryStore.defaultKey))
    }

    @Test func recordingTwiceStaysTrue() {
        let store = UserDefaultsInstrumentHistoryStore(defaults: defaults)
        store.recordConnection()
        store.recordConnection()

        #expect(store.hasConnectedInstrument)
    }
}
