import Foundation

/// Observe the command and its target independently. A slow command must not
/// occupy the serial queue used for preference writes and AX verification.
enum RestartMonitor {
    static func observe(command: Process, oldPID: pid_t, replacement: @Sendable () -> pid_t?,
                        timeout: TimeInterval = 90) async -> Bool {
        let start = ProcessInfo.processInfo.systemUptime
        do {
            try command.run()
        } catch {
            return false
        }
        var status: Int32?
        var newPID: pid_t?
        while true {
            if status == nil && !command.isRunning {
                status = command.terminationStatus
            }
            if newPID == nil, let pid = replacement(), pid != oldPID {
                newPID = pid
            }
            if let status, status != 0 || newPID != nil { return newPID != nil }
            if ProcessInfo.processInfo.systemUptime - start >= timeout {
                if command.isRunning { command.terminate() }
                return newPID != nil
            }
            try? await Task.sleep(nanoseconds: 100_000_000)
        }
    }
}
