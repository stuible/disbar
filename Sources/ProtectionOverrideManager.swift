import AppKit
import CoreFoundation
import Darwin
import Foundation
import notify
import os

struct DetectedClient: Identifiable, Hashable, Sendable {
    let id: String // Client identifier passed to _AXAPIUsage* (bundle ID or executable path)
    let displayName: String
    var isLiveActivityHidden: Bool
    /// The app's bundle, when macOS reported one, for its icon.
    var bundlePath: String? = nil
    /// When the app last used Protection Override, as far as Disbar has seen.
    var lastUsed: Date? = nil
}

enum ProtectionOverrideManager {
    #if DISBAR_TEST
    private static let universalAccessDomainName = "org.disbar.fixture.\(getpid())"
    #else
    private static let universalAccessDomainName = "com.apple.universalaccess"
    #endif
    private static var universalAccessDomain: CFString { universalAccessDomainName as CFString }
    private static let log = Logger(subsystem: "com.stuible.Disbar", category: "liveActivity")

    private typealias GetHiddenFn = @convention(c) (CFString) -> Bool
    private typealias SetHiddenFn = @convention(c) (CFString, Bool) -> Bool

    // dlopen is reference-counted and returns the same handle each time, so no shared pointer is stored.
    private static func libAccessibilityHandle() -> UnsafeMutableRawPointer? {
        dlopen("/usr/lib/libAccessibility.dylib", RTLD_LAZY)
    }

    private static let getHiddenSymbol: GetHiddenFn? = {
        guard let handle = libAccessibilityHandle(),
              let sym = dlsym(handle, "_AXAPIUsageLiveActivityHiddenForClient") else {
            return nil
        }
        return unsafeBitCast(sym, to: GetHiddenFn.self)
    }()

    private static let setHiddenSymbol: SetHiddenFn? = {
        guard let handle = libAccessibilityHandle(),
              let sym = dlsym(handle, "_AXAPIUsageSetLiveActivityHiddenForClient") else {
            return nil
        }
        return unsafeBitCast(sym, to: SetHiddenFn.self)
    }()

    static var isPrivateAPIAvailable: Bool {
        getHiddenSymbol != nil && setHiddenSymbol != nil
    }

    static func isLiveActivityHidden(forClient clientID: String) -> Bool {
        guard let fn = getHiddenSymbol else { return false }
        return fn(clientID as CFString)
    }

    // MARK: - Reading what's saved

    private static let hiddenClientsKey = "APIUsageLiveActivityHiddenClients"
    /// Posted by `_AXAPIUsageSetLiveActivityHiddenForClient` after it saves; AXVisualSupportAgent
    /// listens for it and re-reads the list.
    private static let hiddenClientsChanged = "com.apple.accessibility.api-usage.live-activity-hidden-clients.changed"

    /// com.apple.universalaccess as saved on disk, read by a separate `defaults` process.
    ///
    /// `_AXAPIUsageSetLiveActivityHiddenForClient` writes through CFPreferences, and macOS can refuse
    /// that write. The API still reports success, and this process's own CFPreferences cache (which
    /// the getter reads) shows the unsaved value. A fresh process asks cfprefsd, so it sees the truth.
    /// Credit: this pitfall was documented by NoLive (https://github.com/syscl/NoLive).
    /// Returns nil if the read fails.
    private static func persistedDomain() -> [String: Any]? {
        guard let data = runDefaults(["export", universalAccessDomain as String, "-"]) else { return nil }
        return (try? PropertyListSerialization.propertyList(from: data, format: nil)) as? [String: Any]
    }

    /// The saved hidden-clients list, in order. nil when the value can't be trusted (unreadable
    /// domain, or the key holds something other than a list of strings): never write back on nil,
    /// or other apps' opt-outs would be lost. A missing key is an empty list.
    static func hiddenClients(in domain: [String: Any]?) -> [String]? {
        guard let domain else { return nil }
        guard let value = domain[hiddenClientsKey] else { return [] }
        return value as? [String]
    }

    static func persistedHiddenClients() -> [String]? {
        hiddenClients(in: persistedDomain())
    }

    /// `current` with `ids` added (appended, keeping order, no duplicates) or removed.
    static func updatedHiddenClients(_ current: [String], ids: [String], hidden: Bool) -> [String] {
        var seen = Set<String>()
        let deduped = current.filter { seen.insert($0).inserted }
        if hidden {
            return deduped + ids.filter { seen.insert($0).inserted }
        }
        let removing = Set(ids)
        return deduped.filter { !removing.contains($0) }
    }

    @discardableResult
    private static func runDefaults(_ arguments: [String]) -> Data? {
        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: "/usr/bin/defaults")
        proc.arguments = arguments
        let pipe = Pipe()
        proc.standardOutput = pipe
        proc.standardError = FileHandle.nullDevice
        do { try proc.run() } catch { return nil }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        proc.waitUntilExit()
        return proc.terminationStatus == 0 ? data : nil
    }

    // MARK: - Detected clients

    /// Apps that used Protection Override in the last 90 seconds and aren't in `approved`.
    static func unapproved(_ clients: [DetectedClient], approved: Set<String>, now: Date = Date()) -> [DetectedClient] {
        let me = Bundle.main.bundleIdentifier
        return clients.filter { client in
            guard client.id != me, !approved.contains(client.id), let used = client.lastUsed else { return false }
            return now.timeIntervalSince(used) < 90
        }
    }

    static func detectedClients() -> [DetectedClient] {
        detectedClients(saved: persistedDomain())
    }

    /// `saved` is the on-disk domain, or nil to fall back to this process's CFPreferences cache.
    private static func detectedClients(saved: [String: Any]?) -> [DetectedClient] {
        let stateData: Data?
        let hiddenIDs: [String]
        let persisted = hiddenClients(in: saved)
        if let saved, let persisted {
            stateData = saved["DisplayInUseState"] as? Data
            hiddenIDs = persisted
        } else {
            CFPreferencesAppSynchronize(universalAccessDomain)
            stateData = CFPreferencesCopyValue(
                "DisplayInUseState" as CFString, universalAccessDomain,
                kCFPreferencesCurrentUser, kCFPreferencesAnyHost
            ) as? Data
            hiddenIDs = CFPreferencesCopyValue(
                hiddenClientsKey as CFString, universalAccessDomain,
                kCFPreferencesCurrentUser, kCFPreferencesAnyHost
            ) as? [String] ?? []
        }

        var clientsByID: [String: (name: String, path: String?)] = [:]
        var seen: [String: Date] = [:]

        // 1. Parse DisplayInUseState for all active/recent apps
        if let stateData,
           let plist = try? PropertyListSerialization.propertyList(from: stateData, options: [], format: nil) as? [String: Any],
           let entries = plist["clients"] as? [[String: Any]] {
            for entry in entries {
                guard let clientDict = entry["client"] as? [String: Any],
                      let identityKey = clientDict["identityKey"] as? String else {
                    continue
                }
                let clientID = normalizeIdentityKey(identityKey)
                let displayName = (clientDict["displayName"] as? String) ?? clientID
                clientsByID[clientID] = (displayName, clientDict["bundlePath"] as? String)
                if let used = lastUse(in: entry) { seen[clientID] = max(seen[clientID] ?? .distantPast, used) }
            }
        }

        // 2. Include any already-hidden clients
        for hiddenID in hiddenIDs where clientsByID[hiddenID] == nil {
            clientsByID[hiddenID] = (friendlyName(for: hiddenID), nil)
        }

        let lastUsed = recordLastUse(seen)
        return clientsByID.map { id, client in
            DetectedClient(
                id: id,
                displayName: client.name,
                isLiveActivityHidden: persisted.map { $0.contains(id) } ?? isLiveActivityHidden(forClient: id),
                bundlePath: client.path,
                lastUsed: lastUsed[id]
            )
        }
        .sorted { $0.displayName.localizedCaseInsensitiveCompare($1.displayName) == .orderedAscending }
    }

    /// DisplayInUseState times are seconds of system uptime. The latest one in an entry is when the
    /// app last used Protection Override (macOS saves the state every few seconds while it's in use).
    private static func lastUse(in entry: [String: Any]) -> Date? {
        var times: [Double] = []
        for key in ["addedTime", "lastTimedActivityTime"] {
            if let t = entry[key] as? Double { times.append(t) }
        }
        for tap in entry["taps"] as? [[String: Any]] ?? [] {
            if let t = tap["lastAssertedTime"] as? Double { times.append(t) }
        }
        guard let latest = times.max() else { return nil }
        let uptime = ProcessInfo.processInfo.systemUptime
        return Date().addingTimeInterval(min(0, latest - uptime))
    }

    private static let lastUsedKey = "liveActivityLastUsed"

    /// Merges `seen` into the saved last-use times (which outlive a restart, unlike DisplayInUseState)
    /// and returns them all.
    private static func recordLastUse(_ seen: [String: Date]) -> [String: Date] {
        let defaults = UserDefaults.standard
        var saved = defaults.dictionary(forKey: lastUsedKey) as? [String: Date] ?? [:]
        var changed = false
        for (id, date) in seen where date > (saved[id] ?? .distantPast).addingTimeInterval(30) {
            saved[id] = date
            changed = true
        }
        if changed { defaults.set(saved, forKey: lastUsedKey) }
        return saved
    }

    // MARK: - Writing

    /// Serializes every read-modify-write of the list, and keeps the `defaults` processes off main.
    private static let queue = DispatchQueue(label: "com.stuible.Disbar.liveActivity", qos: .utility)
    private static let applyQueued = OSAllocatedUnfairLock(initialState: false)

    /// Before modes existed: true meant "hide for every app", false "show".
    private static let legacyAutomaticKey = "hideLiveActivitiesAutomatically"
    private static let modeKey = "liveActivityMode"
    static let hideNewAppsKey = "hideLiveActivityForNewApps"
    /// Apps Disbar has already seen, so Selected Apps can tell which ones are new.
    private static let knownKey = "knownLiveActivityClients"
    /// Apps removed from the Selected Apps list with the minus button.
    private static let removedKey = "removedLiveActivityClients"
    private static let originalsKey = "originalLiveActivityStates"
    private static let restoring = OSAllocatedUnfairLock(initialState: false)

    static var mode: LiveActivityMode {
        let defaults = UserDefaults.standard
        if let raw = defaults.string(forKey: modeKey), let mode = LiveActivityMode(rawValue: raw) { return mode }
        return defaults.object(forKey: legacyAutomaticKey) as? Bool ?? true ? .allApps : .shown
    }

    static var removedClients: Set<String> {
        Set(UserDefaults.standard.stringArray(forKey: removedKey) ?? [])
    }

    /// The writes need ~/Library/Preferences; without access macOS rejects them.
    private static var canWrite: Bool {
        #if DISBAR_TEST
        true
        #else
        FileAccess.preferencesWritable()
        #endif
    }

    /// Applies the current mode in the background: All Apps hides every detected client, Selected
    /// Apps hides only new ones (when "New apps" is on). Disbar itself is always hidden. Calls that
    /// arrive while one is already waiting to run are folded into it, so bursts of events cost one pass.
    static func applyInBackground() {
        guard isPrivateAPIAvailable else { return }
        let alreadyQueued = applyQueued.withLock { queued in
            defer { queued = true }
            return queued
        }
        guard !alreadyQueued else { return }
        queue.async {
            applyQueued.withLock { $0 = false }
            guard !restoring.withLock({ $0 }), canWrite else { return }
            switch mode {
            case .allApps:
                setAllDetected(true, includingSelf: true)
            case .selectedApps:
                hideNewClients()
            case .shown:
                rememberKnown(detectedClients().map(\.id))
            }
        }
    }

    /// Saves the mode and applies it, then calls `completion` on main with the refreshed client list.
    /// All Apps hides everything; Shown undoes Disbar's own hides; Selected Apps starts from what's hidden now.
    static func setModeInBackground(_ newMode: LiveActivityMode, completion: @escaping @MainActor @Sendable ([DetectedClient]) -> Void) {
        // Saved right away, so a window closing straight after sees the new mode. Without access the
        // change is applied later, by applyInBackground, once access is back.
        let defaults = UserDefaults.standard
        defaults.set(newMode.rawValue, forKey: modeKey)
        // All Apps and Shown cover every app, so apps removed from the Selected Apps list come back.
        if newMode != .selectedApps { defaults.removeObject(forKey: removedKey) }
        queue.async {
            // During uninstall restore, skip the change but still report back so callers never hang.
            if canWrite && !restoring.withLock({ $0 }) {
                if isPrivateAPIAvailable {
                    switch newMode {
                    case .allApps: setAllDetected(true, includingSelf: true)
                    case .shown: showHiddenByDisbar()
                    case .selectedApps: rememberKnown(detectedClients().map(\.id))
                    }
                }
            }
            let clients = detectedClients()
            DispatchQueue.main.async { completion(clients) }
        }
    }

    /// Hides or shows the Live Activity for specific apps (Selected Apps), then reports back on main.
    static func setHiddenInBackground(_ hidden: Bool, forClients ids: [String], completion: @escaping @MainActor @Sendable ([DetectedClient]) -> Void) {
        queue.async {
            if canWrite && !restoring.withLock({ $0 }) {
                setClients(ids, hidden: hidden)
            }
            let clients = detectedClients()
            DispatchQueue.main.async { completion(clients) }
        }
    }

    /// Adds an app to the Selected Apps list (with the plus button), hiding its Live Activity.
    static func addInBackground(clientID: String, completion: @escaping @MainActor @Sendable ([DetectedClient]) -> Void) {
        changeListInBackground(clientID: clientID, adding: true, completion: completion)
    }

    /// Removes an app from the Selected Apps list (with the minus button), showing its Live Activity.
    static func removeInBackground(clientID: String, completion: @escaping @MainActor @Sendable ([DetectedClient]) -> Void) {
        changeListInBackground(clientID: clientID, adding: false, completion: completion)
    }

    /// The list only changes once the Live Activity change is saved, so a refused write never leaves
    /// an app hidden but missing from the list.
    private static func changeListInBackground(clientID: String, adding: Bool, completion: @escaping @MainActor @Sendable ([DetectedClient]) -> Void) {
        queue.async {
            if canWrite && !restoring.withLock({ $0 }) {
                setClients([clientID], hidden: adding)
                if persistedHiddenClients()?.contains(clientID) == adding {
                    let removed = adding ? removedClients.subtracting([clientID]) : removedClients.union([clientID])
                    UserDefaults.standard.set(Array(removed).sorted(), forKey: removedKey)
                    if adding { rememberKnown([clientID]) }
                }
            }
            let clients = detectedClients()
            DispatchQueue.main.async { completion(clients) }
        }
    }

    private static func rememberKnown(_ ids: [String]) {
        let defaults = UserDefaults.standard
        let known = Set(defaults.stringArray(forKey: knownKey) ?? [])
        let updated = known.union(ids)
        if updated != known { defaults.set(Array(updated).sorted(), forKey: knownKey) }
    }

    /// Selected Apps: apps seen for the first time follow "New apps". Disbar itself is always hidden.
    private static func hideNewClients() {
        let defaults = UserDefaults.standard
        let known = Set(defaults.stringArray(forKey: knownKey) ?? [])
        let ids = detectedClients().map(\.id)
        let newApps = ids.filter { !known.contains($0) && defaults.bool(forKey: hideNewAppsKey) }
        let me = Bundle.main.bundleIdentifier.map { [$0] } ?? []
        setClients(newApps + me, hidden: true)
        // A new app counts as seen only once its hide is saved, so a failed write is retried.
        let saved = Set(persistedHiddenClients() ?? [])
        rememberKnown(ids.filter { !newApps.contains($0) || saved.contains($0) })
    }

    /// Calls `body` on main once every change queued so far has been written.
    static func afterPendingWrites(_ body: @escaping @MainActor @Sendable () -> Void) {
        queue.async { DispatchQueue.main.async(execute: body) }
    }

    /// Reads the client list in the background (after any pending writes) and returns it on main.
    static func loadDetectedClients(completion: @escaping @MainActor @Sendable ([DetectedClient]) -> Void) {
        queue.async {
            let clients = detectedClients()
            DispatchQueue.main.async { completion(clients) }
        }
    }

    static func restore() async -> Bool {
        restoring.withLock { $0 = true }
        return await withCheckedContinuation { continuation in
            queue.async {
                let ok = restoreOriginals()
                // Restore runs right before quitting; on failure let the app keep working.
                if !ok { restoring.withLock { $0 = false } }
                continuation.resume(returning: ok)
            }
        }
    }

    private static func restoreOriginals() -> Bool {
        let defaults = UserDefaults.standard
        guard let originals = defaults.dictionary(forKey: originalsKey) as? [String: Bool] else { return true }
        for hidden in [true, false] {
            let ids = originals.filter { $0.value == hidden }.map(\.key)
            guard !ids.isEmpty else { continue }
            guard let saved = persistedHiddenClients() else { return false }
            setHidden(hidden, forClients: ids, savedBefore: saved)
        }
        guard let saved = persistedHiddenClients(),
              originals.allSatisfy({ saved.contains($0.key) == $0.value }) else { return false }
        defaults.removeObject(forKey: originalsKey)
        return true
    }

    /// Shown: shows the apps Disbar hid. Apps that were hidden before Disbar stay hidden, since
    /// in this mode Disbar leaves the Live Activity alone.
    private static func showHiddenByDisbar() {
        rememberKnown(detectedClients().map(\.id))
        let originals = UserDefaults.standard.dictionary(forKey: originalsKey) as? [String: Bool] ?? [:]
        guard let saved = persistedHiddenClients() else { return }
        setClients(saved.filter { originals[$0] == false }, hidden: false)
    }

    private static func setAllDetected(_ hidden: Bool, includingSelf: Bool) {
        var ids = detectedClients().map(\.id)
        rememberKnown(ids)
        if includingSelf, let bid = Bundle.main.bundleIdentifier, !ids.contains(bid) {
            ids.append(bid)
        }
        // Showing covers every client in the hidden list, but only active clients count as detected
        // once shown. Re-hide the ones that were hidden before Disbar showed them, or they're lost.
        if hidden {
            let originals = UserDefaults.standard.dictionary(forKey: originalsKey) as? [String: Bool] ?? [:]
            for (id, wasHidden) in originals.sorted(by: { $0.key < $1.key }) where wasHidden && !ids.contains(id) {
                ids.append(id)
            }
        }
        setClients(ids, hidden: hidden)
    }

    private static func setClients(_ ids: [String], hidden: Bool) {
        guard !ids.isEmpty else { return }
        guard let before = persistedHiddenClients() else {
            log.error("Cannot save original Live Activity settings. Skipping change.")
            return
        }
        let defaults = UserDefaults.standard
        var originals = defaults.dictionary(forKey: originalsKey) as? [String: Bool] ?? [:]
        let candidates = ids.filter { originals[$0] == nil && before.contains($0) != hidden }
        setHidden(hidden, forClients: ids, savedBefore: before)
        // Record originals only for changes that actually reached disk, so a failed write never
        // makes uninstall "restore" apps Disbar didn't change.
        guard !candidates.isEmpty, let after = persistedHiddenClients() else { return }
        let changed = candidates.filter { after.contains($0) == hidden }
        guard !changed.isEmpty else { return }
        for id in changed { originals[id] = !hidden }
        defaults.set(originals, forKey: originalsKey)
    }

    /// The private setter first. If macOS didn't save that (seen on 27.3: cfprefsd rejects the
    /// in-process write), fall back to `/usr/bin/defaults`, which runs as a separate process with
    /// Disbar's Full Disk Access, then post the same notification the setter would have. Writes only
    /// from a list just read back from disk, never from a failed read. Credit: Firas Aleem (#9).
    private static func setHidden(_ hidden: Bool, forClients ids: [String], savedBefore: [String]) {
        let pending = ids.filter { savedBefore.contains($0) != hidden }
        guard !pending.isEmpty else { return }
        #if !DISBAR_TEST
        // Without the private setter, the defaults fallback below still saves the change.
        if let setter = setHiddenSymbol {
            for id in pending { _ = setter(id as CFString, hidden) }
        }
        #endif

        let verb = hidden ? "hidden" : "shown"
        guard let afterSetter = persistedHiddenClients() else {
            log.error("Couldn't read back com.apple.universalaccess to verify Live Activity changes")
            return
        }
        let unsaved = pending.filter { afterSetter.contains($0) != hidden }
        if unsaved.isEmpty {
            log.notice("Live Activity \(verb, privacy: .public) for \(pending.count) app(s); saved on disk")
            return
        }

        log.notice("macOS didn't save the Live Activity change for \(unsaved.joined(separator: ", "), privacy: .public); writing with defaults")
        let updated = updatedHiddenClients(afterSetter, ids: unsaved, hidden: hidden)
        if runDefaults(["write", universalAccessDomain as String, hiddenClientsKey, "-array"] + updated) != nil {
            #if !DISBAR_TEST
            notify_post(hiddenClientsChanged)
            #endif
        }

        let stillUnsaved = persistedHiddenClients().map { saved in unsaved.filter { saved.contains($0) != hidden } } ?? unsaved
        if stillUnsaved.isEmpty {
            log.notice("Live Activity \(verb, privacy: .public) for \(pending.count) app(s); saved on disk via defaults")
        } else {
            log.error("Couldn't save the Live Activity change for \(stillUnsaved.joined(separator: ", "), privacy: .public); check access to ~/Library/Preferences")
        }
    }

    private static func normalizeIdentityKey(_ key: String) -> String {
        if key.hasPrefix("bundle:") {
            return String(key.dropFirst("bundle:".count))
        }
        if key.hasPrefix("path:") {
            return String(key.dropFirst("path:".count))
        }
        return key
    }

    private static func friendlyName(for clientID: String) -> String {
        if clientID.hasPrefix("/") {
            return URL(fileURLWithPath: clientID).lastPathComponent
        }
        if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: clientID) {
            return url.deletingPathExtension().lastPathComponent
        }
        return clientID
    }
}
