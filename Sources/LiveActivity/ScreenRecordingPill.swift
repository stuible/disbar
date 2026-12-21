import Foundation
import os

/// Hides the screen recording Live Activity (issue #18). macOS 27.3 shows it as Screenshot's
/// (`com.apple.screencaptureui`) for every recording, so it can't be told apart per recording app.
///
/// liveactivitiesd keeps a per-app on/off list, and an entry of 0 turns that app's Live Activities
/// off. macOS keeps the entry across restarts and shows no menu bar icon in its place, so unlike
/// Protection Override nothing has to run in the background. The system's privacy dot isn't a Live
/// Activity and isn't touched.
enum ScreenRecordingPill {
    static let clientID = "com.apple.screencaptureui"
    static let recordsKey = "AppAuthorizationRecords"
    #if DISBAR_TEST
    static let domain = "org.disbar.fixture.\(getpid()).liveactivities"
    #else
    static let domain = "com.apple.liveactivitiesd"
    #endif

    /// What the entry was before Disbar changed it: "missing", or its number.
    private static let backupKey = "originalScreenRecordingAuthorization"
    private static let missing = "missing"
    private static let queue = DispatchQueue(label: "com.stuible.Disbar.screenRecordingPill", qos: .userInitiated)
    private static let log = Logger(subsystem: "com.stuible.Disbar", category: "screenRecordingPill")

    // MARK: - Reading

    /// The saved records, read by a separate process so an unsaved write in this one never counts.
    /// nil when they can't be read or aren't in a format Disbar knows: never write back on nil, or
    /// other apps' choices would be lost.
    private static func records() -> [String: Any]? {
        guard let data = run(["export", domain, "-"]),
              let saved = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any]
        else { return nil }
        guard let value = saved[recordsKey] else { return [:] }
        return value as? [String: Any]
    }

    static func isHidden(in records: [String: Any]) -> Bool {
        (records[clientID] as? NSNumber)?.intValue == 0
    }

    // MARK: - Changing

    /// Hides the pill, or puts back what was there before Disbar hid it. Returns whether it was saved.
    @discardableResult
    static func setHidden(_ hidden: Bool) -> Bool {
        guard let before = records() else {
            log.error("Couldn't read Live Activity records. Skipping change.")
            return false
        }
        let defaults = UserDefaults.standard
        guard isHidden(in: before) != hidden else {
            // Already shown again some other way: nothing is left to restore.
            if !hidden { defaults.removeObject(forKey: backupKey) }
            return true
        }

        if hidden {
            // -dict-add leaves every other app's entry alone.
            _ = run(["write", domain, recordsKey, "-dict-add", clientID, "-int", "0"])
        } else if let original = defaults.string(forKey: backupKey).flatMap(Int.init) {
            _ = run(["write", domain, recordsKey, "-dict-add", clientID, "-int", String(original)])
        } else {
            var others = before
            others[clientID] = nil
            if others.isEmpty {
                _ = run(["delete", domain, recordsKey])
            } else if let data = try? PropertyListSerialization.data(fromPropertyList: others, format: .xml, options: 0) {
                _ = run(["write", domain, recordsKey, String(decoding: data, as: UTF8.self)])
            }
        }

        guard let after = records(), isHidden(in: after) == hidden else {
            log.error("macOS didn't save the screen recording Live Activity change")
            return false
        }
        // The original is recorded only once the change is saved, so uninstall never undoes a change
        // Disbar didn't make.
        if hidden {
            defaults.set((before[clientID] as? NSNumber)?.stringValue ?? missing, forKey: backupKey)
        } else {
            defaults.removeObject(forKey: backupKey)
        }
        return true
    }

    /// Uninstall: undoes Disbar's change. A pill the user hid without Disbar stays hidden.
    static func restore() async -> Bool {
        await withCheckedContinuation { continuation in
            queue.async {
                let changed = UserDefaults.standard.object(forKey: backupKey) != nil
                continuation.resume(returning: !changed || setHidden(false))
            }
        }
    }

    // MARK: - From the window

    /// Reads the saved state in the background, after any pending change. nil when it can't be read.
    static func load(completion: @escaping @MainActor @Sendable (Bool?) -> Void) {
        queue.async {
            let hidden = records().map(isHidden(in:))
            DispatchQueue.main.async { completion(hidden) }
        }
    }

    static func setHiddenInBackground(_ hidden: Bool, completion: @escaping @MainActor @Sendable (_ saved: Bool) -> Void) {
        queue.async {
            let saved = setHidden(hidden)
            DispatchQueue.main.async { completion(saved) }
        }
    }

    /// Calls `body` on main once every change queued so far has been written.
    static func afterPendingWrites(_ body: @escaping @MainActor @Sendable () -> Void) {
        queue.async { DispatchQueue.main.async(execute: body) }
    }

    /// Runs `/usr/bin/defaults` and returns its output, or nil if it failed.
    private static func run(_ arguments: [String]) -> Data? {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/defaults")
        process.arguments = arguments
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = FileHandle.nullDevice
        do { try process.run() } catch { return nil }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return process.terminationStatus == 0 ? data : nil
    }
}
