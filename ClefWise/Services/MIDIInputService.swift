//
//  MIDIInputService.swift
//  ClefWise
//

import CoreMIDI
import Foundation

/// Listens to every Core MIDI source (including connected Bluetooth devices)
/// and emits parsed `MIDIMessage`s.
final class MIDIInputService: MIDIInputServiceProtocol {
    private var client = MIDIClientRef()
    private var inputPort = MIDIPortRef()
    private var connectedSources: Set<MIDIEndpointRef> = []
    private let broadcaster = StreamBroadcaster<MIDIMessage>(replaysLatest: false)

    var messages: AsyncStream<MIDIMessage> { broadcaster.stream() }

    init() {
        let (rawStream, rawContinuation) = AsyncStream<MIDIMessage>.makeStream(bufferingPolicy: .bufferingNewest(256))

        let clientStatus = MIDIClientCreateWithBlock("ClefWise" as CFString, &client, Self.makeNotifyBlock { [weak self] in
            let owner = self
            Task { @MainActor in owner?.refreshSources() }
        })
        guard clientStatus == noErr else {
            print("MIDIInputService: failed to create client (\(clientStatus))")
            return
        }

        let portStatus = MIDIInputPortCreateWithProtocol(
            client, "ClefWise Input" as CFString, ._1_0, &inputPort,
            Self.makeReceiveBlock(continuation: rawContinuation)
        )
        guard portStatus == noErr else {
            print("MIDIInputService: failed to create input port (\(portStatus))")
            return
        }

        // Forward messages from the real-time MIDI thread to subscribers on the main actor.
        Task { [weak self] in
            for await message in rawStream {
                self?.broadcaster.send(message)
            }
        }

        refreshSources()
    }

    deinit {
        MIDIPortDispose(inputPort)
        MIDIClientDispose(client)
    }

    /// Connects newly added sources and forgets removed ones.
    /// Bluetooth sources are skipped: `BluetoothMIDIService` reads those directly.
    private func refreshSources() {
        let current = Set(
            (0..<MIDIGetNumberOfSources())
                .map { MIDIGetSource($0) }
                .filter { $0 != 0 && !Self.isBluetoothSource($0) }
        )

        for source in current.subtracting(connectedSources) {
            MIDIPortConnectSource(inputPort, source, nil)
        }
        for source in connectedSources.subtracting(current) {
            MIDIPortDisconnectSource(inputPort, source)
        }
        connectedSources = current
    }

    private static func isBluetoothSource(_ source: MIDIEndpointRef) -> Bool {
        var entity = MIDIEntityRef()
        var device = MIDIDeviceRef()
        guard MIDIEndpointGetEntity(source, &entity) == noErr,
              MIDIEntityGetDevice(entity, &device) == noErr
        else { return false }

        var driverOwner: Unmanaged<CFString>?
        guard MIDIObjectGetStringProperty(device, kMIDIPropertyDriverOwner, &driverOwner) == noErr,
              let owner = driverOwner?.takeRetainedValue() as String?
        else { return false }
        return owner.localizedCaseInsensitiveContains("bluetooth")
    }

    // MARK: - Core MIDI callbacks (called off the main thread)

    private nonisolated static func makeNotifyBlock(onChange: @escaping @Sendable () -> Void) -> MIDINotifyBlock {
        { notification in
            switch notification.pointee.messageID {
            case .msgSetupChanged, .msgObjectAdded, .msgObjectRemoved:
                onChange()
            default:
                break
            }
        }
    }

    private nonisolated static func makeReceiveBlock(
        continuation: AsyncStream<MIDIMessage>.Continuation
    ) -> MIDIReceiveBlock {
        { eventList, _ in
            for packet in eventList.unsafeSequence() {
                let wordCount = Int(packet.pointee.wordCount)
                withUnsafeBytes(of: packet.pointee.words) { raw in
                    let words = raw.bindMemory(to: UInt32.self)
                    var index = 0
                    while index < wordCount {
                        let word = words[index]
                        if let message = MIDIMessage(umpWord: word) {
                            continuation.yield(message)
                        }
                        index += MIDIMessage.umpWordCount[Int(word >> 28)]
                    }
                }
            }
        }
    }
}
