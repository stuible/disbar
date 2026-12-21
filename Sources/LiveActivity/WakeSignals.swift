import Foundation
import os

// Log delivery is advisory. Require an AX hit on the target before any write, or, without
// Protection Override, treat what the log says as a hint and never as proof of what's on screen.
final class WakeSignals: Sendable {
    private let registration = OSAllocatedUnfairLock(initialState: Date.distantPast)
    private let lastSnapshotRegistration = OSAllocatedUnfairLock(initialState: Date.distantPast)
    private let lastUnregister = OSAllocatedUnfairLock(initialState: Date.distantPast)
    private let pending = OSAllocatedUnfairLock<DispatchSemaphore?>(initialState: nil)
    private let unregisterWaiter = OSAllocatedUnfairLock<DispatchSemaphore?>(initialState: nil)
    private let streamReady = OSAllocatedUnfairLock(initialState: false)

    func observe(_ line: String) {
        guard line.contains(" MenuBarAgent[") else { return }
        let agent = line.contains("com.apple.accessibility.AXVisualSupportAgent")
            && line.contains("com.apple.appkit.status-items:")
        if agent, line.contains("Registered new scene:") {
            let now = Date()
            registration.withLock { $0 = now }
            if line.contains("Snapshot-") { lastSnapshotRegistration.withLock { $0 = now } }
        } else if agent, line.contains("Unregistering scene:") {
            lastUnregister.withLock { $0 = Date() }
            unregisterWaiter.withLock { waiter in
                waiter?.signal()
                waiter = nil
            }
        } else if line.contains("Preferences: changed 'trackedApplications'") {
            pending.withLock { waiter in
                waiter?.signal()
                waiter = nil
            }
        }
    }

    func registered(since wake: Date) -> Bool {
        registration.withLock { $0 >= wake && Date().timeIntervalSince($0) < 3 }
    }

    /// Any status-item scene of the fallback icon registered (no freshness limit, unlike `registered`).
    func statusItemRegistered(since date: Date) -> Bool {
        registration.withLock { $0 >= date }
    }

    /// A Snapshot scene of the fallback icon registered, as happens when it is allowed again.
    func snapshotRegistered(since date: Date) -> Bool {
        lastSnapshotRegistration.withLock { $0 >= date }
    }

    func unregistered(since date: Date) -> Bool {
        lastUnregister.withLock { $0 >= date }
    }

    func arm() -> DispatchSemaphore {
        let waiter = DispatchSemaphore(value: 0)
        pending.withLock { $0 = waiter }
        return waiter
    }

    /// Armed right before the allowlist change that should make MenuBarAgent drop the icon.
    func armUnregister() -> DispatchSemaphore {
        let waiter = DispatchSemaphore(value: 0)
        unregisterWaiter.withLock { $0 = waiter }
        return waiter
    }

    /// True once `log stream` has printed its header, so lines that follow won't be missed.
    var isStreamReady: Bool { streamReady.withLock { $0 } }
    func markStreamReady() { streamReady.withLock { $0 = true } }
    func markStreamStopped() { streamReady.withLock { $0 = false } }
}
