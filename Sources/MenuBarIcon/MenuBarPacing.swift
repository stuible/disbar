import Foundation

/// An allowlist write never moves the deadline for the next menu bar restart.
struct MenuBarPacing {
    private(set) var restartAfter: TimeInterval = 0
    private(set) var flipAfter: TimeInterval = 0
    private var restarts = 0
    private var flips = 0

    func canFlip(at now: TimeInterval, pending: Bool, remaining: Int, failures: Int, limit: Int) -> Bool {
        let waiting = remaining > 0 && (pending || now < restartAfter)
        return now >= flipAfter && (waiting || failures < limit)
    }

    mutating func restarted(at now: TimeInterval) {
        restarts += 1
        restartAfter = now + (restarts == 1 ? 30 : 90)
        flips = 0
        flipAfter = now + 10
    }

    // Only advance the first flip after a restart. Preserve backoff if a
    // regular retry already ran while the replacement was starting.
    mutating func replacementReady(at now: TimeInterval) -> Bool {
        guard restarts > 0, flips == 0, now < restartAfter else { return false }
        flipAfter = min(flipAfter, now)
        return true
    }

    mutating func flipped(at now: TimeInterval) {
        flipAfter = now + min(10 * pow(2, Double(flips)), 300)
        flips += 1
    }
}
