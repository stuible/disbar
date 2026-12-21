// Run with bash scripts/test-pacing.sh. Compiled alongside the hider for private budget access.
extension ControlCenterMenuBarHider {
    @MainActor static func testPacing() {
        let event = #"2026-12-16 10:15:43.717 Df MenuBarAgent[14759:be06] [com.apple.menubar:scenes] SceneWorkspace clientDidConnectWith: 13890 Optional("com.apple.accessibility.AXVisualSupportAgent")"#
        precondition(LiveActivityLogWatcher.connectedAgent(in: event) == 14759)
        precondition(LiveActivityLogWatcher.connectedAgent(in: event.replacingOccurrences(
            of: "AXVisualSupportAgent", with: "OtherAgent")) == nil)
        precondition(LiveActivityLogWatcher.connectedAgent(in: "Filtering the log data") == nil)
        let signals = WakeSignals()
        let wake = Date()
        let scene = "Df MenuBarAgent[123:abc] Registered new scene: com.apple.accessibility.AXVisualSupportAgent"
        signals.observe(scene.replacingOccurrences(of: "AXVisualSupportAgent", with: "OtherAgent"))
        precondition(!signals.registered(since: wake))
        signals.observe(scene)
        precondition(signals.registered(since: wake))
        precondition(!signals.registered(since: .distantFuture))
        let change = "Df MenuBarAgent[123:abc] Preferences: changed 'trackedApplications'"
        signals.observe(change)
        let waiter = signals.arm()
        signals.observe(change.replacingOccurrences(of: "MenuBarAgent", with: "OtherAgent"))
        precondition(waiter.wait(timeout: .now()) == .timedOut)
        signals.observe(change)
        signals.observe(change)
        precondition(waiter.wait(timeout: .now()) == .success)
        precondition(waiter.wait(timeout: .now()) == .timedOut)
        print("PASS: wake registration and one-shot preference signal")
        let now = Date()
        let recent = DetectedClient(id: "com.example.new", displayName: "New", isLiveActivityHidden: true,
                                    lastUsed: now.addingTimeInterval(-10))
        let stale = DetectedClient(id: "com.example.old", displayName: "Old", isLiveActivityHidden: true,
                                   lastUsed: now.addingTimeInterval(-600))
        precondition(TrustStore.untrustedInControl([recent, stale], trusted: [], now: now).map(\.id) == ["com.example.new"])
        precondition(TrustStore.untrustedInControl([recent, stale], trusted: ["com.example.new"], now: now).isEmpty)
        precondition(TrustStore.untrustedInControl([recent, stale], trusted: [], now: now,
                                                   tapOwners: ["com.example.old"]).count == 2)
        print("PASS: only recent or tap-owning untrusted apps count as in control")
        var ready = MenuBarPacing()
        precondition(!ready.replacementReady(at: 1))
        ready.restarted(at: 10)
        precondition(ready.replacementReady(at: 13))
        precondition(ready.flipAfter == 13 && ready.restartAfter == 40)
        ready.flipped(at: 16)
        precondition(!ready.replacementReady(at: 17) && ready.flipAfter == 26)
        print("PASS: scene sender PID, unrelated logs, fast flip and preserved backoff")
        var clock = MenuBarPacing()
        precondition(clock.restartAfter == 0 && clock.flipAfter == 0)
        noteIconVisible(inLaunchWindow: true)
        precondition(takeAutomaticRestart())
        clock.restarted(at: 10)
        precondition(clock.flipAfter == 20 && clock.restartAfter == 40)
        precondition(!clock.canFlip(at: 19, pending: true, remaining: 2, failures: 1, limit: 1))
        precondition(clock.canFlip(at: 45, pending: true, remaining: 2, failures: 1, limit: 1))
        precondition(!clock.canFlip(at: 45, pending: false, remaining: 2, failures: 1, limit: 1))
        precondition(!clock.canFlip(at: 45, pending: true, remaining: 0, failures: 2, limit: 2))
        clock.flipped(at: 25)
        precondition(clock.flipAfter == 35 && clock.restartAfter == 40)
        precondition(takeAutomaticRestart())
        clock.restarted(at: 40)
        clock.flipped(at: 55)
        precondition(clock.flipAfter == 65 && clock.restartAfter == 130)
        precondition(takeAutomaticRestart())
        precondition(!takeAutomaticRestart())
        precondition(!noteIconAbsent())
        precondition(!takeAutomaticRestart())
        budget.withLock { $0.hiddenSince = Date().addingTimeInterval(-61) }
        precondition(IconState.unavailable.visible == nil)
        precondition(IconState.hidden.visible == false)
        precondition(IconState.visible(.zero).visible == true)
        interruptAbsence()
        precondition(!noteIconAbsent() && !takeAutomaticRestart())
        budget.withLock { $0.hiddenSince = Date().addingTimeInterval(-61) }
        precondition(noteIconAbsent())
        print("PASS: unknown AX state interrupts hidden confirmation without restoring budget")
        noteIconVisible(inLaunchWindow: false)
        precondition(takeAutomaticRestart() && !takeAutomaticRestart())
        print("PASS: independent deadlines, launch cap, sustained absence and single restart re-arm")
    }
}

@main enum TestRunner {
    @MainActor static func main() async throws {
        ControlCenterMenuBarHider.testPacing()
        testHiddenClients()
        #if DISBAR_TEST
        await testEarlyClientDetection()
        await ControlCenterMenuBarHider.testRestore()
        #endif
        let old = Process()
        old.executableURL = URL(fileURLWithPath: "/bin/sleep")
        old.arguments = ["0.4"]
        try old.run()
        let command = Process()
        command.executableURL = URL(fileURLWithPath: "/usr/bin/true")
        let replaced = await RestartMonitor.observe(command: command, oldPID: old.processIdentifier,
            replacement: { old.isRunning ? old.processIdentifier : getpid() }, timeout: 5)
        precondition(replaced && !old.isRunning)
        let slow = Process()
        slow.executableURL = URL(fileURLWithPath: "/bin/sleep")
        slow.arguments = ["5"]
        let timedOut = await RestartMonitor.observe(command: slow, oldPID: getpid(),
            replacement: { getpid() }, timeout: 0.3)
        precondition(!timedOut)
        while slow.isRunning { try await Task.sleep(nanoseconds: 20_000_000) }
        precondition(slow.terminationReason == .uncaughtSignal)
        print("PASS: delayed replacement and timeout using isolated helper processes")
    }
}

func testHiddenClients() {
    typealias M = ProtectionOverrideManager
    let key = "APIUsageLiveActivityHiddenClients"
    // A failed read, or a value of the wrong type, must never be treated as an empty list.
    precondition(M.hiddenClients(in: nil) == nil)
    precondition(M.hiddenClients(in: [key: "oops"]) == nil)
    precondition(M.hiddenClients(in: [key: [1, 2]]) == nil)
    precondition(M.hiddenClients(in: ["Other": 1]) == [])
    precondition(M.hiddenClients(in: [key: ["b", "a"]]) == ["b", "a"])
    print("PASS: unreadable or malformed hidden list reads as nil, missing key as empty")

    let saved = ["user.set", "com.x", "/bin/tool"]
    precondition(M.updatedHiddenClients(saved, ids: ["com.new", "com.x"], hidden: true)
        == ["user.set", "com.x", "/bin/tool", "com.new"])
    precondition(M.updatedHiddenClients(["a", "a", "b"], ids: ["c", "c"], hidden: true) == ["a", "b", "c"])
    precondition(M.updatedHiddenClients(saved, ids: ["com.x"], hidden: false) == ["user.set", "/bin/tool"])
    precondition(M.updatedHiddenClients(["only"], ids: ["only"], hidden: false) == [])
    precondition(M.updatedHiddenClients(saved, ids: ["user.set"], hidden: true) == saved)
    precondition(M.updatedHiddenClients(saved, ids: ["missing"], hidden: false) == saved)
    print("PASS: hidden list updates keep order and unrelated opt-outs, without duplicates")
}

#if DISBAR_TEST
extension ControlCenterMenuBarHider {
    static func testRestore() async {
        let target = "org.disbar.fixture.\(getpid())"
        let group = target + ".group"
        let domain = NSHomeDirectory() + "/Library/Preferences/" + group
        let key = "example"
        let defaults = UserDefaults.standard
        defer {
            runProcess("/usr/bin/defaults", arguments: ["-currentHost", "delete", target])
            for name in [group, target, ProcessInfo.processInfo.processName] {
                defaults.removePersistentDomain(forName: name)
            }
        }

        let pair: [Any] = [["bundle": ["_0": target]], ["isAllowed": true, "extra": "keep"] as [String: Any]]
        let data = try! PropertyListSerialization.data(fromPropertyList: pair, format: .binary, options: 0)
        let hex = data.map { String(format: "%02x", $0) }.joined()
        precondition(runProcess("/usr/bin/defaults", arguments: ["write", domain, "trackedApplications", "-data", hex]) == 0)
        precondition(runProcess("/usr/bin/defaults", arguments: ["-currentHost", "write", target, key, "-bool", "true"]) == 0)
        precondition(applyIfNeeded(domainPath: domain, targetBundleID: target, statusItemKey: key).changed)
        precondition(runProcessOutput("/usr/bin/defaults", arguments: ["read", target, key]) == "0\n")
        guard case .alreadyApplied = applyIfNeeded(domainPath: domain, targetBundleID: target, statusItemKey: key) else {
            preconditionFailure("A second application should require no changes")
        }
        for allowed in [true, false] {
            precondition(writeTrackedEntry(domainPath: domain, targetBundleID: target, allowed: allowed))
            let entries = try! readTrackedArray(domainPath: domain)
            let value = entries[1] as! [String: Any]
            precondition(value["extra"] as? String == "keep" && value["isAllowed"] as? Bool == allowed)
        }
        precondition(restoreMenu(domain: domain, target: target, key: key))
        precondition(NSArray(array: try! readTrackedArray(domainPath: domain)).isEqual(to: pair))
        precondition(runProcessOutput("/usr/bin/defaults", arguments: ["-currentHost", "read", target, key]) == "1\n")
        precondition(runProcessOutput("/usr/bin/defaults", arguments: ["read", target, key]) == nil)
        print("PASS: restore original menu visibility and complete tracked entry after repeated writes")

        precondition(runProcess("/usr/bin/defaults", arguments: ["write", domain, "trackedApplications", "-data", "ff"]) == 0)
        guard case .unsupported = applyIfNeeded(domainPath: domain, targetBundleID: target, statusItemKey: key) else {
            preconditionFailure("Malformed allowlist should prevent all writes")
        }
        precondition(!writeTrackedEntry(domainPath: domain, targetBundleID: target, allowed: true))
        precondition(runProcessOutput("/usr/bin/defaults", arguments: ["read", target, key]) == nil)
        print("PASS: malformed allowlist blocks apply and live flips")

        typealias M = ProtectionOverrideManager
        let suite = UserDefaults(suiteName: target)!
        let state = ["clients": [["client": ["identityKey": "bundle:active"]]]]
        suite.set(try! PropertyListSerialization.data(fromPropertyList: state, format: .binary, options: 0),
                  forKey: "DisplayInUseState")
        suite.set(["original"], forKey: "APIUsageLiveActivityHiddenClients")
        suite.synchronize()
        precondition(M.persistedHiddenClients() == ["original"])
        let me = Bundle.main.bundleIdentifier.map { [$0] } ?? []
        M.applyInBackground()
        _ = await withCheckedContinuation { c in M.loadDetectedClients { c.resume(returning: $0) } }
        precondition(M.persistedHiddenClients() == ["original", "active"] + me)
        await withCheckedContinuation { c in M.setModeInBackground(.shown) { _ in c.resume() } }
        M.applyInBackground()
        await withCheckedContinuation { c in M.loadDetectedClients { _ in c.resume() } }
        // Shown undoes only Disbar's hides: "original" was hidden before Disbar, so it stays hidden.
        precondition(M.persistedHiddenClients() == ["original"])
        // Hide again: clients hidden before Show was turned on come back, not just active ones.
        await withCheckedContinuation { c in M.setModeInBackground(.allApps) { _ in c.resume() } }
        precondition(Set(M.persistedHiddenClients() ?? []) == Set(["original", "active"] + me))
        print("PASS: automatic checks respect Show and All Apps hides every app again")

        // Selected Apps: per-app changes stick, and a new app follows "New apps".
        func addClient(_ id: String) {
            let clients = ["active", id].map { ["client": ["identityKey": "bundle:\($0)"]] }
            suite.set(try! PropertyListSerialization.data(fromPropertyList: ["clients": clients], format: .binary, options: 0),
                      forKey: "DisplayInUseState")
            suite.synchronize()
        }
        await withCheckedContinuation { c in M.setModeInBackground(.selectedApps) { _ in c.resume() } }
        await withCheckedContinuation { c in M.setHiddenInBackground(false, forClients: ["active"]) { _ in c.resume() } }
        addClient("newcomer")
        M.applyInBackground()
        await withCheckedContinuation { c in M.loadDetectedClients { _ in c.resume() } }
        precondition(M.persistedHiddenClients()?.contains("active") == false)
        precondition(M.persistedHiddenClients()?.contains("newcomer") == false)
        defaults.set(true, forKey: M.hideNewAppsKey)
        addClient("second")
        M.applyInBackground()
        await withCheckedContinuation { c in M.loadDetectedClients { _ in c.resume() } }
        precondition(M.persistedHiddenClients()?.contains("second") == true)
        precondition(M.persistedHiddenClients()?.contains("active") == false)
        print("PASS: Selected Apps keeps per-app choices and hides new apps only when asked")

        // Removing an active app hides it from the list while active, then forgets it once it leaves
        // DisplayInUseState so relaunching it later treats it like a new app again.
        await withCheckedContinuation { c in M.removeInBackground(clientID: "second") { _ in c.resume() } }
        precondition(M.persistedHiddenClients()?.contains("second") == false)
        precondition(M.removedClients.contains("second"))
        M.applyInBackground()
        await withCheckedContinuation { c in M.loadDetectedClients { _ in c.resume() } }
        precondition(M.persistedHiddenClients()?.contains("second") == false)
        // App quits and drops out of DisplayInUseState -> pruned & forgotten.
        suite.set(try! PropertyListSerialization.data(
            fromPropertyList: ["clients": [["client": ["identityKey": "bundle:active"]]]],
            format: .binary, options: 0), forKey: "DisplayInUseState")
        suite.synchronize()
        M.applyInBackground()
        await withCheckedContinuation { c in M.loadDetectedClients { _ in c.resume() } }
        precondition(!M.removedClients.contains("second"))
        // App relaunches and re-enters DisplayInUseState -> hidden again because "New apps" is on.
        addClient("second")
        M.applyInBackground()
        await withCheckedContinuation { c in M.loadDetectedClients { _ in c.resume() } }
        precondition(M.persistedHiddenClients()?.contains("second") == true)
        print("PASS: removing an app forgets it after it leaves DisplayInUseState")

        // Lingering Live Activity: remove an app, let it leave DisplayInUseState, then switch to
        // All Apps while it's still absent -> All Apps re-hides it immediately.
        await withCheckedContinuation { c in M.removeInBackground(clientID: "second") { _ in c.resume() } }
        suite.set(try! PropertyListSerialization.data(
            fromPropertyList: ["clients": [["client": ["identityKey": "bundle:active"]]]],
            format: .binary, options: 0), forKey: "DisplayInUseState")
        suite.synchronize()
        M.applyInBackground()
        await withCheckedContinuation { c in M.loadDetectedClients { _ in c.resume() } }
        precondition(M.persistedHiddenClients()?.contains("second") == false)
        await withCheckedContinuation { c in M.setModeInBackground(.allApps) { _ in c.resume() } }
        precondition(M.persistedHiddenClients()?.contains("second") == true)
        print("PASS: switching to All Apps re-hides recently removed apps even after they leave DisplayInUseState")

        let ok = await M.restore()
        precondition(ok && M.persistedHiddenClients() == ["original"])
        print("PASS: uninstall restores original opt-outs")
    }
}

@MainActor
func testEarlyClientDetection() async {
    typealias M = ProtectionOverrideManager

    // 1. Tap owner filtering
    let bundles: [pid_t: String] = [
        10: "com.example.AppA",
        11: "com.example.AppB",
        12: "com.apple.Siri",
        13: "com.stuible.Disbar",
        14: "",
        15: "com.example.AppA",
    ]
    let filtered = M.filterTapOwners([
        (enabled: true, isDefault: true, pid: 10),
        (enabled: false, isDefault: true, pid: 11),  // disabled
        (enabled: true, isDefault: false, pid: 11),  // listen-only
        (enabled: true, isDefault: true, pid: 12),   // Apple
        (enabled: true, isDefault: true, pid: 13),   // Disbar itself
        (enabled: true, isDefault: true, pid: 14),   // empty bundle ID
        (enabled: true, isDefault: true, pid: 99),   // unresolved PID
        (enabled: true, isDefault: true, pid: 0),    // invalid PID
        (enabled: true, isDefault: true, pid: 15),   // duplicate bundle ID
    ], excludingBundleID: "com.stuible.Disbar") { bundles[$0] }
    precondition(filtered == ["com.example.AppA"])

    // 2. KVO on DisplayInUseState: client set changes fire, timestamp-only updates don't
    let domain = "org.disbar.fixture.\(getpid())"
    var kvoHits = 0

    let watcher = LiveActivityClientWatcher(
        domainName: domain,
        onClientStateChanged: { kvoHits += 1 },
        onEventTapAdded: {}
    )
    watcher.start()

    let suite = UserDefaults(suiteName: domain)!
    func makeState(_ clients: [(String, Double)]) -> Data {
        let entries = clients.map { id, ts in
            ["client": ["identityKey": id], "lastTimedActivityTime": ts] as [String: Any]
        }
        return try! PropertyListSerialization.data(fromPropertyList: ["clients": entries], format: .binary, options: 0)
    }
    suite.set(makeState([("bundle:app1", 10.0)]), forKey: "DisplayInUseState")
    for _ in 0..<20 where kvoHits == 0 {
        try? await Task.sleep(for: .milliseconds(10))
    }
    precondition(kvoHits == 1, "Expected KVO to fire when client set changes, got \(kvoHits)")

    // Timestamp-only update for the same client should not fire
    suite.set(makeState([("bundle:app1", 20.0)]), forKey: "DisplayInUseState")
    try? await Task.sleep(for: .milliseconds(50))
    precondition(kvoHits == 1, "Expected timestamp-only DisplayInUseState update to be ignored, got \(kvoHits)")

    // Adding a second client should fire
    suite.set(makeState([("bundle:app1", 25.0), ("bundle:app2", 25.0)]), forKey: "DisplayInUseState")
    for _ in 0..<20 where kvoHits < 2 {
        try? await Task.sleep(for: .milliseconds(10))
    }
    precondition(kvoHits == 2, "Expected KVO to fire on new client, got \(kvoHits)")

    // Unrecognized payload fires conservatively
    suite.set(Data([1, 2, 3]), forKey: "DisplayInUseState")
    for _ in 0..<20 where kvoHits < 3 {
        try? await Task.sleep(for: .milliseconds(10))
    }
    precondition(kvoHits == 3, "Expected unrecognized DisplayInUseState payload to fire, got \(kvoHits)")

    // Stopping the watcher prevents further callbacks
    watcher.stop()
    suite.set(makeState([("bundle:app3", 30.0)]), forKey: "DisplayInUseState")
    try? await Task.sleep(for: .milliseconds(50))
    precondition(kvoHits == 3, "Expected no KVO callbacks after stop(), got \(kvoHits)")
    print("PASS: tap owner filtering and KVO DisplayInUseState observation")
}
#endif
