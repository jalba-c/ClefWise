//
//  InstrumentHistoryStore.swift
//  ClefWise
//

import Foundation

/// Remembers whether an instrument has ever connected.
protocol InstrumentHistoryStoring {
    var hasConnectedInstrument: Bool { get }
    func recordConnection()
}

/// Keeps the instrument history as one `Bool` in `UserDefaults`.
final class UserDefaultsInstrumentHistoryStore: InstrumentHistoryStoring {
    static let defaultKey = "hasConnectedInstrument"

    private let defaults: UserDefaults
    private let key: String

    init(defaults: UserDefaults = .standard, key: String = UserDefaultsInstrumentHistoryStore.defaultKey) {
        self.defaults = defaults
        self.key = key
    }

    var hasConnectedInstrument: Bool { defaults.bool(forKey: key) }

    func recordConnection() {
        defaults.set(true, forKey: key)
    }
}
