//
//  PracticeSettingsStore.swift
//  ClefWise
//

import Foundation
import os

/// Loads and saves the practice settings.
protocol PracticeSettingsStoring {
    /// The saved settings, or `.standard` when none are saved or they can't be read.
    func load() -> PracticeSettings
    func save(_ settings: PracticeSettings)
}

/// Stores the practice settings as JSON under one `UserDefaults` key.
final class UserDefaultsPracticeSettingsStore: PracticeSettingsStoring {
    static let defaultKey = "practiceSettings"

    private let defaults: UserDefaults
    private let key: String
    private let logger = Logger(subsystem: "ClefWise", category: "PracticeSettingsStore")

    init(defaults: UserDefaults = .standard, key: String = UserDefaultsPracticeSettingsStore.defaultKey) {
        self.defaults = defaults
        self.key = key
    }

    func load() -> PracticeSettings {
        guard let data = defaults.data(forKey: key) else { return .standard }
        do {
            return try JSONDecoder().decode(PracticeSettings.self, from: data)
        } catch {
            logger.error("Couldn't read saved practice settings, using the standard ones: \(error.localizedDescription)")
            return .standard
        }
    }

    func save(_ settings: PracticeSettings) {
        do {
            defaults.set(try JSONEncoder().encode(settings), forKey: key)
        } catch {
            logger.error("Couldn't save practice settings: \(error.localizedDescription)")
        }
    }
}
