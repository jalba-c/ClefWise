//
//  StreamBroadcaster.swift
//  ClefWise
//

import Foundation

/// Fans a value out to any number of `AsyncStream` subscribers.
/// When `replaysLatest` is true, new subscribers immediately receive the current value.
final class StreamBroadcaster<Element: Sendable> {
    private var continuations: [UUID: AsyncStream<Element>.Continuation] = [:]
    private(set) var latest: Element?
    private let replaysLatest: Bool

    init(initial: Element? = nil, replaysLatest: Bool = true) {
        self.latest = initial
        self.replaysLatest = replaysLatest
    }

    func stream() -> AsyncStream<Element> {
        let (stream, continuation) = AsyncStream<Element>.makeStream(bufferingPolicy: .bufferingNewest(64))
        let id = UUID()
        continuations[id] = continuation
        continuation.onTermination = { [weak self] _ in
            let owner = self
            Task { @MainActor in owner?.continuations[id] = nil }
        }
        if replaysLatest, let latest {
            continuation.yield(latest)
        }
        return stream
    }

    func send(_ value: Element) {
        latest = value
        for continuation in continuations.values {
            continuation.yield(value)
        }
    }
}
