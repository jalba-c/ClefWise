//
//  InstrumentOnboarding.swift
//  ClefWise
//

import Observation

/// Decides when to open the Instrument sheet by itself: on launch, until an instrument
/// has connected once.
@Observable
final class InstrumentOnboarding {
    @ObservationIgnored private let store: InstrumentHistoryStoring
    @ObservationIgnored private var hasPromptedThisLaunch = false

    init(store: InstrumentHistoryStoring) {
        self.store = store
    }

    /// True once per launch while no instrument has ever connected and none is connected now.
    /// Calling it uses up this launch's prompt.
    func shouldPromptOnLaunch(isInstrumentConnected: Bool) -> Bool {
        guard !hasPromptedThisLaunch else { return false }
        hasPromptedThisLaunch = true
        return !isInstrumentConnected && !store.hasConnectedInstrument
    }

    /// Call whenever the connection status changes; a connection is remembered for later launches.
    func connectionChanged(isConnected: Bool) {
        guard isConnected, !store.hasConnectedInstrument else { return }
        store.recordConnection()
    }
}
