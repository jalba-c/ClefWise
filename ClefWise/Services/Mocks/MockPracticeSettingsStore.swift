//
//  MockPracticeSettingsStore.swift
//  ClefWise
//

// Mocks for previews and tests only: left out of Release builds.
#if DEBUG

/// In-memory practice settings store for previews and tests.
final class MockPracticeSettingsStore: PracticeSettingsStoring {
    private(set) var settings: PracticeSettings
    /// Every value passed to `save`, oldest first.
    private(set) var savedSettings: [PracticeSettings] = []

    init(settings: PracticeSettings = .standard) {
        self.settings = settings
    }

    func load() -> PracticeSettings { settings }

    func save(_ settings: PracticeSettings) {
        self.settings = settings
        savedSettings.append(settings)
    }
}

#endif
