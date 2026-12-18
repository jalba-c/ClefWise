//
//  InstrumentOnboardingTests.swift
//  ClefWiseTests
//

import Foundation
import Testing
@testable import ClefWise

@MainActor
struct InstrumentOnboardingTests {
    @Test func promptsOnFirstLaunch() {
        let onboarding = InstrumentOnboarding(store: MockInstrumentHistoryStore(hasConnectedInstrument: false))
        #expect(onboarding.shouldPromptOnLaunch(isInstrumentConnected: false))
    }

    @Test func promptsOnlyOncePerLaunch() {
        let onboarding = InstrumentOnboarding(store: MockInstrumentHistoryStore(hasConnectedInstrument: false))
        _ = onboarding.shouldPromptOnLaunch(isInstrumentConnected: false)
        #expect(!onboarding.shouldPromptOnLaunch(isInstrumentConnected: false))
    }

    @Test func noPromptWhenAlreadyConnected() {
        let onboarding = InstrumentOnboarding(store: MockInstrumentHistoryStore(hasConnectedInstrument: false))
        #expect(!onboarding.shouldPromptOnLaunch(isInstrumentConnected: true))
    }

    @Test func noPromptAfterAnEarlierConnection() {
        let onboarding = InstrumentOnboarding(store: MockInstrumentHistoryStore(hasConnectedInstrument: true))
        #expect(!onboarding.shouldPromptOnLaunch(isInstrumentConnected: false))
    }

    @Test func aConnectionIsRememberedForTheNextLaunch() {
        let store = MockInstrumentHistoryStore(hasConnectedInstrument: false)
        InstrumentOnboarding(store: store).connectionChanged(isConnected: true)

        let nextLaunch = InstrumentOnboarding(store: store)
        #expect(!nextLaunch.shouldPromptOnLaunch(isInstrumentConnected: false))
    }

    @Test func disconnectingOrReconnectingRecordsNothingNew() {
        let store = MockInstrumentHistoryStore(hasConnectedInstrument: false)
        let onboarding = InstrumentOnboarding(store: store)

        onboarding.connectionChanged(isConnected: false)
        #expect(store.recordCount == 0)

        onboarding.connectionChanged(isConnected: true)
        onboarding.connectionChanged(isConnected: true)
        #expect(store.recordCount == 1)
    }

    @Test func userDefaultsStoreRemembersAConnection() throws {
        let suiteName = "ClefWiseTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        #expect(!UserDefaultsInstrumentHistoryStore(defaults: defaults).hasConnectedInstrument)
        UserDefaultsInstrumentHistoryStore(defaults: defaults).recordConnection()
        #expect(UserDefaultsInstrumentHistoryStore(defaults: defaults).hasConnectedInstrument)
    }
}
