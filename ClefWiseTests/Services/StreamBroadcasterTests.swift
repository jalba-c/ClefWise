//
//  StreamBroadcasterTests.swift
//  ClefWiseTests
//

import Testing
@testable import ClefWise

@MainActor
struct StreamBroadcasterTests {
    @Test func newSubscriberGetsTheLatestValueWhenReplaying() async {
        let broadcaster = StreamBroadcaster<Int>(initial: 1)
        broadcaster.send(2)

        var iterator = broadcaster.stream().makeAsyncIterator()

        #expect(await iterator.next() == 2)
    }

    @Test func newSubscriberGetsNothingOldWithoutReplay() async {
        let broadcaster = StreamBroadcaster<Int>(initial: 1, replaysLatest: false)
        broadcaster.send(2)

        var iterator = broadcaster.stream().makeAsyncIterator()
        broadcaster.send(3)

        // 3 arrives first: neither 1 nor 2 was replayed.
        #expect(await iterator.next() == 3)
    }

    @Test func noInitialValueMeansNothingToReplay() async {
        let broadcaster = StreamBroadcaster<Int>()

        var iterator = broadcaster.stream().makeAsyncIterator()
        broadcaster.send(5)

        #expect(broadcaster.latest == 5)
        #expect(await iterator.next() == 5)
    }

    @Test func everySubscriberGetsEveryValueInOrder() async {
        let broadcaster = StreamBroadcaster<Int>(replaysLatest: false)
        var first = broadcaster.stream().makeAsyncIterator()
        var second = broadcaster.stream().makeAsyncIterator()

        broadcaster.send(1)
        broadcaster.send(2)

        #expect(await first.next() == 1)
        #expect(await first.next() == 2)
        #expect(await second.next() == 1)
        #expect(await second.next() == 2)
    }

    @Test func aCancelledSubscriberDoesNotStopOthers() async {
        let broadcaster = StreamBroadcaster<Int>(replaysLatest: false)
        let cancelled = Task { for await _ in broadcaster.stream() {} }
        var remaining = broadcaster.stream().makeAsyncIterator()

        cancelled.cancel()
        await cancelled.value
        broadcaster.send(7)

        #expect(await remaining.next() == 7)
    }
}
