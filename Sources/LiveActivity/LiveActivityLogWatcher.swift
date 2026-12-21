import Foundation
import os

/// Streams the public unified log so Disbar reacts the moment macOS starts a Protection Override
/// Live Activity or re-shows its fallback menu bar icon, instead of waiting for a timer.
@MainActor
final class LiveActivityLogWatcher {
    nonisolated let signals = WakeSignals()
    private var process: Process?
    private let onConnection: @MainActor (pid_t) -> Void
    private let onEvent: @MainActor (LogEvent) -> Void
    private var shouldRun = false

    init(onConnection: @escaping @MainActor (pid_t) -> Void, onEvent: @escaping @MainActor (LogEvent) -> Void) {
        self.onConnection = onConnection
        self.onEvent = onEvent
    }

    // The PID in the message belongs to the client. Use the emitting process
    // from the compact log prefix to match the replacement MenuBarAgent.
    nonisolated static func connectedAgent(in line: String) -> pid_t? {
        guard line.contains("SceneWorkspace clientDidConnectWith:"),
              line.contains(#""com.apple.accessibility.AXVisualSupportAgent""#),
              let prefix = line.range(of: " MenuBarAgent["),
              let end = line[prefix.upperBound...].firstIndex(of: ":"),
              let pid = pid_t(line[prefix.upperBound..<end]), pid > 0 else { return nil }
        return pid
    }

    /// The status item of the fallback icon is the only `AXVisualSupportAgent` scene that counts:
    /// its Live Activity scenes (`liveactivity-…`) come and go whenever Disbar hides one.
    nonisolated static func classify(line: String) -> LogEvent? {
        if line.hasPrefix("Filtering the log data") { return nil }
        if line.contains(" MenuBarAgent["),
           line.contains("com.apple.accessibility.AXVisualSupportAgent"),
           line.contains("com.apple.appkit.status-items:") {
            if line.contains("Registered new scene:") {
                return .statusItemRegistered(isSnapshot: line.contains("Snapshot-"))
            }
            if line.contains("Unregistering scene:") { return .statusItemUnregistered }
        }
        if line.contains(" MenuBarAgent["), line.contains("Preferences: changed 'trackedApplications'") {
            return .trackedPreferencesChanged
        }
        if line.contains(" AXVisualSupportAgent["), line.contains("Showing the menu extra") {
            return .menuExtraShown
        }
        if line.contains(": active") { return .liveActivityActive }
        return nil
    }

    func start() {
        shouldRun = true
        guard process == nil else { return }
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/log")
        p.arguments = [
            "stream", "--style", "compact", "--level", "default", "--predicate",
            #"(process == "MenuBarAgent" AND ((category == "SystemItemMenuBarPreferences" AND eventMessage CONTAINS "trackedApplications") OR (category == "ProcessWorkspace" AND eventMessage CONTAINS "AXVisualSupportAgent" AND eventMessage CONTAINS "com.apple.appkit.status-items:" AND (eventMessage CONTAINS "Registered new scene" OR eventMessage CONTAINS "Unregistering scene")))) OR (process == "MenuBarAgent" AND category == "liveActivities" AND eventMessage CONTAINS "active") OR (process == "MenuBarAgent" AND category == "scenes" AND eventMessage CONTAINS "clientDidConnectWith" AND eventMessage CONTAINS "AXVisualSupportAgent") OR (process == "AXVisualSupportAgent" AND eventMessage CONTAINS "Showing the menu extra")"#
        ]
        let pipe = Pipe()
        p.standardOutput = pipe
        p.standardError = FileHandle.nullDevice
        let signals = signals
        let onConnection = onConnection
        let onEvent = onEvent
        // One buffer per process. The handler runs serially; the lock just makes that checkable.
        let buffer = OSAllocatedUnfairLock(initialState: Data())
        pipe.fileHandleForReading.readabilityHandler = { h in
            let data = h.availableData
            guard !data.isEmpty else {
                h.readabilityHandler = nil
                return
            }
            let lines = buffer.withLock { buffer in
                buffer.append(data)
                var lines: [String] = []
                while let nl = buffer.firstIndex(of: 0x0A) {
                    lines.append(String(decoding: buffer[..<nl], as: UTF8.self))
                    buffer.removeSubrange(...nl)
                }
                return lines
            }
            for line in lines {
                // The stream header echoes the predicate, including "Showing the menu extra", so it
                // never counts as an event. It does tell us the stream is attached.
                if line.hasPrefix("Filtering the log data") {
                    signals.markStreamReady()
                    continue
                }
                signals.observe(line)
                if let pid = Self.connectedAgent(in: line) {
                    Task { @MainActor in onConnection(pid) }
                } else if let event = Self.classify(line: line) {
                    switch event {
                    case .statusItemUnregistered, .trackedPreferencesChanged:
                        break // `signals` already handled these on this thread.
                    default:
                        Task { @MainActor in onEvent(event) }
                    }
                }
            }
        }
        p.terminationHandler = { [weak self] ended in
            signals.markStreamStopped()
            Task { @MainActor [weak self] in
                pipe.fileHandleForReading.readabilityHandler = nil
                // A stop()/start() may already have replaced this process; leave the new one alone.
                // The strong reference is scoped to this closure so the backoff doesn't keep the watcher alive.
                let restart: Bool = {
                    guard let self, self.process === ended else { return false }
                    self.process = nil
                    return self.shouldRun
                }()
                guard restart else { return }
                try? await Task.sleep(for: .seconds(2))
                if let self, self.shouldRun { self.start() }
            }
        }
        do { try p.run(); process = p } catch { process = nil }
    }

    func stop() {
        shouldRun = false
        signals.markStreamStopped()
        if let process, process.isRunning { process.terminate() }
        (process?.standardOutput as? Pipe)?.fileHandleForReading.readabilityHandler = nil
        process = nil
    }

    isolated deinit { stop() }
}
