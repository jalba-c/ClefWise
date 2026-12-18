//
//  UserDefaultsPracticeSettingsStoreTests.swift
//  ClefWiseTests
//

import Foundation
import Testing
@testable import ClefWise

/// Each test uses its own `UserDefaults` suite, removed when the test ends.
@MainActor
final class UserDefaultsPracticeSettingsStoreTests {
    private let suiteName = "ClefWiseTests.\(UUID().uuidString)"
    private let defaults: UserDefaults

    init() throws {
        defaults = try #require(UserDefaults(suiteName: suiteName))
    }

    deinit {
        UserDefaults().removePersistentDomain(forName: suiteName)
    }

    @Test func loadsStandardWhenNothingIsSaved() {
        let store = UserDefaultsPracticeSettingsStore(defaults: defaults)
        #expect(store.load() == .standard)
    }

    @Test func savedSettingsLoadBack() {
        let settings = PracticeSettings(clef: .bass, letters: ["C", "G"], usesExtendedRange: true, notation: .solfege)

        UserDefaultsPracticeSettingsStore(defaults: defaults).save(settings)

        #expect(UserDefaultsPracticeSettingsStore(defaults: defaults).load() == settings)
    }

    @Test func storesReadableJSON() throws {
        let settings = PracticeSettings(clef: .bass, letters: ["C"], usesExtendedRange: false, notation: .solfege)
        UserDefaultsPracticeSettingsStore(defaults: defaults).save(settings)

        let data = try #require(defaults.data(forKey: UserDefaultsPracticeSettingsStore.defaultKey))
        let json = try #require(String(data: data, encoding: .utf8))
        #expect(json.contains(#""clef":"bass""#))
        #expect(json.contains(#""notation":"solfege""#))
    }

    @Test func corruptDataLoadsStandard() {
        defaults.set(Data("not json".utf8), forKey: UserDefaultsPracticeSettingsStore.defaultKey)
        let store = UserDefaultsPracticeSettingsStore(defaults: defaults)
        #expect(store.load() == .standard)
    }
}
