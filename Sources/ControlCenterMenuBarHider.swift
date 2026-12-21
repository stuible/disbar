import AppKit
import ApplicationServices
import CoreGraphics
import Foundation
import os

@MainActor
final class ControlCenterMenuBarHider {
    static let shared = ControlCenterMenuBarHider()

    private let targetBundleID = "com.apple.accessibility.AXVisualSupportAgent"
    private let statusItemKey = "NSStatusItem VisibleCC Item-0"

    private let workQueue = DispatchQueue(label: "com.stuible.Disbar.ControlCenterHider", qos: .utility)

    private var isRunning = false
    /// Bumped whenever watchers stop or menu bar hiding is disabled, so work started earlier
    /// (e.g. a manual Reapply or in-flight flip) can't re-hide the icon after preferences are restored.
    private let session = OSAllocatedUnfairLock(initialState: 0)
    private nonisolated var currentSession: Int { session.withLock { $0 } }
    private func bumpSession() { session.withLock { $0 += 1 } }
    private var isApplying = false
    private var isFlipping = false
    private var pacing = MenuBarPacing()
    private var uptime: TimeInterval { ProcessInfo.processInfo.systemUptime }
    private var lastFlipAttempt: Date = .distantPast
    private var workspaceObservers: [NSObjectProtocol] = []
    private var verifyTimer: Timer?
    private var logWatcher: LiveActivityLogWatcher?
    private var clientWatcher: LiveActivityClientWatcher?
    private var pendingEventWork: [DispatchWorkItem] = []

    private(set) var statusError: String?
    /// macOS stores the menu bar list in a format Disbar doesn't understand (a newer macOS, #12).
    private(set) var isUnsupported = false
    /// False while the menu bar icon is shown: the watchers then only keep Live Activities hidden.
    var hidesIcon = true
    /// Called when macOS reports Protection Override activity, so the menu bar icon for untrusted
    /// apps can be re-evaluated.
    var onClientActivity: (@MainActor (_ hold: Bool) -> Void)?
    private(set) var isApplied: Bool = false
    private(set) var iconCurrentlyVisible: Bool = false

    private var controlCenterPrefsDir: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Group Containers/group.com.apple.controlcenter/Library/Preferences")
    }

    private var controlCenterDomainPath: String {
        controlCenterPrefsDir
            .appendingPathComponent("group.com.apple.controlcenter")
            .path
    }

    private var controlCenterPlistURL: URL {
        controlCenterPrefsDir
            .appendingPathComponent("group.com.apple.controlcenter.plist")
    }

    private init() {}

    /// Checks whether this process can read (scoped access or Full Disk Access) the Control Center group container.
    var hasFullDiskAccess: Bool { Self.fullDiskAccessGranted() }

    /// Safe to call from any thread.
    nonisolated static func fullDiskAccessGranted() -> Bool {
        let dir = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Group Containers/group.com.apple.controlcenter/Library/Preferences")
        if FileManager.default.isReadableFile(atPath: dir.appendingPathComponent("group.com.apple.controlcenter.plist").path) {
            return true
        }
        return (try? FileManager.default.contentsOfDirectory(atPath: dir.path)) != nil
    }

    func start(forceRestart: Bool = false) {
        if !didStartOnce {
            didStartOnce = true
            launchWindowEnds = Date().addingTimeInterval(Self.launchWindow)
        }
        guard !isRunning else {
            if forceRestart { ensureHidden(forceRestart: true) }
            return
        }
        isRunning = true
        if hidesIcon || forceRestart { statusError = nil }

        installObservers()
        ensureHidden(forceRestart: forceRestart)

        logWatcher = LiveActivityLogWatcher(onConnection: { [weak self] pid in
            self?.connectedAgent = pid
        }) { [weak self] in
            self?.handleLogEvent()
        }
        logWatcher?.start()

        clientWatcher = LiveActivityClientWatcher(
            onClientStateChanged: { [weak self] in
                self?.onClientActivity?(true)
                ProtectionOverrideManager.applyInBackground()
            },
            onEventTapAdded: { [weak self] in
                self?.onClientActivity?(true)
                ProtectionOverrideManager.hideActiveTapOwnersInBackground { [weak self] in
                    guard let self, self.isRunning, self.hidesIcon else { return }
                    self.expectIcon()
                    self.ensureHidden()
                }
                ProtectionOverrideManager.applyInBackground()
            }
        )
        clientWatcher?.start()

        verifyTimer?.invalidate()
        verifyTimer = Timer.scheduledTimer(withTimeInterval: 15.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.onClientActivity?(false)
                self?.ensureHidden(forceRestart: false)
            }
        }
        verifyTimer?.tolerance = 3.0
    }

    /// Stops background watchers without reverting the Control Center preference (used on app termination).
    func stopWatchers() {
        bumpSession()
        guard isRunning else { return }
        isRunning = false
        iconExpectedUntil = .distantPast
        pendingEventWork.forEach { $0.cancel() }
        verifyTimer?.invalidate()
        verifyTimer = nil
        replacementRetry?.cancel()
        connectedAgent = nil
        logWatcher?.stop()
        logWatcher = nil
        clientWatcher?.stop()
        clientWatcher = nil
        removeObservers()
    }

    /// Calls `body` on main once every preference change queued so far has finished.
    func afterPendingWrites(_ body: @escaping @MainActor @Sendable () -> Void) {
        workQueue.async { DispatchQueue.main.async(execute: body) }
    }

    /// The menu bar icon switch was turned on: put macOS's settings back, restarting MenuBarAgent only
    /// if the icon doesn't come back by itself. Keeps Live Activity watchers running if they're active.
    func disableAndRestore(then completion: @escaping @MainActor () -> Void = {}) {
        restorePreferences(restartMenuBar: false, stopAllWatchers: false) { [weak self] ok in
            if !ok { self?.statusError = "Could not restore menu bar settings. Check Disbar’s access to its settings files." }
            completion()
        }
    }

    /// `restartMenuBar`: always restart MenuBarAgent after a change (uninstall, where reliability
    /// matters most), or only when the icon doesn't reappear on its own.
    /// `stopAllWatchers`: stops Live Activity watchers too (uninstall); false cancels only menu bar work.
    func restorePreferences(restartMenuBar: Bool = true, stopAllWatchers: Bool = true, completion: @escaping @MainActor (Bool) -> Void) {
        restoresInFlight += 1
        let completion: @MainActor (Bool) -> Void = { [weak self] ok in
            self?.restoresInFlight -= 1
            completion(ok)
        }
        if stopAllWatchers {
            stopWatchers()
        } else {
            bumpSession()
            iconExpectedUntil = .distantPast
            replacementRetry?.cancel()
        }
        isApplied = false
        iconCurrentlyVisible = false
        statusError = nil
        let domain = controlCenterDomainPath
        let target = targetBundleID
        let key = statusItemKey
        workQueue.async {
            let changed = UserDefaults.standard.object(forKey: Self.visibleBackup) != nil ||
                UserDefaults.standard.object(forKey: Self.anyHostBackup) != nil ||
                UserDefaults.standard.object(forKey: Self.trackedBackup) != nil
            let ok = Self.restoreMenu(domain: domain, target: target, key: key)
            if ok && changed && (restartMenuBar || !Self.iconReturnsWithoutRestart()) {
                Self.runProcess("/usr/bin/killall", arguments: ["MenuBarAgent"])
            }
            DispatchQueue.main.async { completion(ok) }
        }
    }

    /// After the settings are restored, waits for MenuBarAgent and AXVisualSupportAgent to notice and
    /// show the icon again. True when that's confirmed, so no restart is needed.
    private nonisolated static func iconReturnsWithoutRestart() -> Bool {
        // Without Protection Override, Disbar can't see the menu bar, so restart to be sure.
        guard AXIsProcessTrusted() else {
            log.notice("Menu bar icon restored; can't check it without Protection Override, restarting MenuBarAgent")
            return false
        }
        let inUse = ProtectionOverrideManager.hasRecentlyUsedHiddenClient()
        guard inUse else {
            // macOS shows the icon only while an app uses Protection Override with its Live Activity
            // hidden, so there's nothing to check now. Restart so it's sure to appear next time.
            log.notice("Menu bar icon restored; nothing to check it against now, restarting MenuBarAgent")
            return false
        }
        let deadline = Date().addingTimeInterval(3)
        while Date() < deadline {
            if case .visible = iconState() {
                log.notice("Menu bar icon restored and shown again without restarting MenuBarAgent")
                return true
            }
            Thread.sleep(forTimeInterval: 0.25)
        }
        log.notice("Menu bar icon restored but didn't reappear within 3 s, restarting MenuBarAgent")
        return false
    }

    /// The icon should be hidden, but Disbar is out of automatic attempts for now: no restarts left
    /// and live flips waiting out their long backoff (2 to 30 minutes).
    /// Restores of macOS's menu bar settings still running (each may restart MenuBarAgent).
    private(set) var restoresInFlight = 0
    var isRestoring: Bool { restoresInFlight > 0 }

    var hasGivenUpOnIcon: Bool {
        hidesIcon && Self.automaticRestartsRemaining == 0 && consecutiveFlipFailures >= 2
            && !isApplying && !isFlipping && !restartPending
    }

    /// Live check (needs Protection Override/Accessibility): is the Protection Override icon on screen right now?
    nonisolated static func isIconVisibleNow() -> Bool? {
        guard AXIsProcessTrusted() else { return nil }
        return iconState().visible
    }

    /// A Live Activity started or the fallback icon was re-shown: hide immediately, then re-check
    /// shortly after (macOS registers the new client in DisplayInUseState a moment later).
    private func handleLogEvent() {
        guard isRunning else { return }
        onClientActivity?(true)
        ProtectionOverrideManager.hideActiveTapOwnersInBackground { [weak self] in
            guard let self, self.isRunning, self.hidesIcon else { return }
            self.expectIcon()
            self.ensureHidden()
        }
        if Date() < iconExpectedUntil {
            ensureHidden()
        }
        // A new event restarts the schedule, so a burst of events runs it once.
        pendingEventWork.forEach { $0.cancel() }
        pendingEventWork = [
            (0.25, DispatchWorkItem { [weak self] in self?.ensureHidden(forceRestart: false) }),
            (1.25, DispatchWorkItem { [weak self] in
                ProtectionOverrideManager.applyInBackground()
                self?.onClientActivity?(true)
            }),
            (2.75, DispatchWorkItem { [weak self] in self?.ensureHidden(forceRestart: false) }),
        ].map { delay, work in
            DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: work)
            return work
        }
    }

    /// macOS is about to show the icon (the Mac woke, or the user just hid a Live Activity): remove it
    /// as soon as MenuBarAgent registers it instead of waiting for it to stay on screen for 3 s.
    func expectIcon() {
        iconExpectedUntil = Date().addingTimeInterval(15)
    }

    func ensureHidden(forceRestart: Bool = false) {
        guard isRunning || forceRestart else { return }

        ProtectionOverrideManager.applyInBackground()
        guard hidesIcon else { return }

        guard hasFullDiskAccess else {
            isApplied = false
            statusError = "Allow access to the menu bar settings so Disbar can update them."
            return
        }
        guard !isApplying, forceRestart || !isFlipping else { return }
        isApplying = true

        let domain = controlCenterDomainPath
        let target = targetBundleID
        let key = statusItemKey
        let canRestart = !restartPending && (forceRestart ||
            (Self.automaticRestartsRemaining > 0 && uptime >= pacing.restartAfter))
        let trusted = AXIsProcessTrusted()

        // Escalation: the live allowed->disallowed flip can go unnoticed by MenuBarAgent (seen right
        // after login, while other login items are still registering status items). The prefs on disk
        // are correct, so nothing above would restart MenuBarAgent and the icon stays forever. Once the
        // flip has failed, restart MenuBarAgent (what Reapply does) so it re-reads isAllowed=false.
        // This spends the restart budget; once it's empty only the flip (with backoff) is retried.
        let inLaunchWindow = Date() < launchWindowEnds
        let mayEscalate = !forceRestart
            && Self.automaticRestartsRemaining > 0
            && consecutiveFlipFailures >= Self.flipsBeforeRestart
            && AXIsProcessTrusted()
            && canRestart
        // While the icon is (or was just) showing, look on every check, even during a long wait,
        // so a hide is noticed and the episode closes even if Disbar isn't attempting anything.
        let watchIcon = !forceRestart && AXIsProcessTrusted() && Self.episodeActive
        let startedSession = currentSession

        workQueue.async { [weak self] in
            // Re-check on screen right before escalating so a stale flag never triggers a restart.
            var escalate = false
            var confirmedHidden = false
            if mayEscalate || watchIcon {
                switch Self.iconState() {
                case .visible:
                    Self.noteIconVisible(inLaunchWindow: inLaunchWindow)
                    escalate = mayEscalate
                case .unavailable:
                    Self.interruptAbsence()
                case .hidden:
                    confirmedHidden = Self.noteIconAbsent()
                }
            }
            let result = Self.applyIfNeeded(
                domainPath: domain,
                targetBundleID: target,
                statusItemKey: key
            )
            let requested = forceRestart || escalate

            Task { @MainActor [weak self] in
                guard let self else { return }
                self.isApplying = false
                guard self.currentSession == startedSession else { return }
                if confirmedHidden {
                    // Icon has stayed gone: the episode is over, start fresh next time.
                    self.resetEpisodePacing()
                    self.iconCurrentlyVisible = false
                }
                switch result {
                case .alreadyApplied, .applied:
                    self.isApplied = true
                    self.statusError = nil
                    self.isUnsupported = false
                    // With AX access, try a live flip even when the preference needed repair.
                    if canRestart && (requested || (!trusted && result.changed)) {
                        self.requestRestart(manual: forceRestart)
                    } else if !forceRestart {
                        self.removeIconIfVisible(manual: false)
                    }
                case .failed(let message), .unsupported(let message):
                    self.isApplied = false
                    self.statusError = message
                    if case .unsupported = result { self.isUnsupported = true }
                }
            }
        }
    }

    // MARK: - Automatic icon removal

    private var consecutiveFlipFailures = 0
    /// Automatic MenuBarAgent restarts are budgeted per "episode" (the icon showing until Disbar
    /// sees it hidden again):
    ///   - Launch: up to 3 restarts, each after a failed live flip when AX is available.
    ///   - Any later episode: 1 restart, then only flips with backoff.
    ///   - The budget re-arms (to 1) only after the icon was visible and then stays hidden for
    ///     `confirmHiddenAfter` (a brief gap while MenuBarAgent restarts doesn't count), so the menu
    ///     bar is never restarted twice without a real successful hide in between (launch excepted).
    /// All bookkeeping is under one lock and the restart is taken right before `killall`.
    private struct RestartBudget {
        var remaining = 3
        var episodeActive = false
        /// The current episode began during the launch window (1 flip between restarts, not 2).
        var launchEpisode = false
        /// When the icon was first seen missing in the current run of "not visible" observations.
        var hiddenSince: Date?
    }
    private nonisolated static let confirmHiddenAfter: TimeInterval = 60
    private nonisolated static let budget = OSAllocatedUnfairLock(initialState: RestartBudget())
    private nonisolated static let launchWindow: TimeInterval = 120

    private nonisolated static let log = Logger(subsystem: "com.stuible.Disbar", category: "menubar")

    nonisolated static var automaticRestartsRemaining: Int { budget.withLock { $0.remaining } }
    nonisolated static var episodeActive: Bool { budget.withLock { $0.episodeActive } }

    /// Failed flips allowed before the next restart: 1 at launch, 2 later. Once restarts are used
    /// up, flips stop after 2 failures and resume on the long cooldown.
    nonisolated static var flipsBeforeRestart: Int {
        budget.withLock { ($0.launchEpisode && $0.remaining > 0) ? 1 : 2 }
    }

    /// The icon is on screen. Starting a new episode outside the launch window caps the budget at 1.
    private nonisolated static func noteIconVisible(inLaunchWindow: Bool) {
        budget.withLock { b in
            b.hiddenSince = nil
            guard !b.episodeActive else { return }
            b.episodeActive = true
            b.launchEpisode = inLaunchWindow
            if !inLaunchWindow { b.remaining = min(b.remaining, 1) }
        }
    }

    /// The icon isn't on screen. Once it has stayed missing for `confirmHiddenAfter` after an
    /// episode, that's a success: close the episode and re-arm one restart. Returns true then.
    private nonisolated static func noteIconAbsent() -> Bool {
        let now = Date()
        let rearmed = budget.withLock { b -> Bool in
            if b.hiddenSince == nil { b.hiddenSince = now }
            guard b.episodeActive, let since = b.hiddenSince,
                  now.timeIntervalSince(since) >= confirmHiddenAfter else { return false }
            b.episodeActive = false
            b.remaining = 1
            return true
        }
        if rearmed { log.notice("Icon stayed hidden; automatic restart budget re-armed (1)") }
        return rearmed
    }

    private nonisolated static func takeAutomaticRestart() -> Bool {
        let left = budget.withLock { b -> Int? in
            guard b.remaining > 0 else { return nil }
            b.remaining -= 1
            return b.remaining
        }
        if let left {
            log.notice("Automatic MenuBarAgent restart (\(left) left until the icon is hidden)")
        } else {
            log.notice("Skipped MenuBarAgent restart: no automatic restarts left until the icon is hidden")
        }
        return left != nil
    }

    /// After two failed flips, wait 2m, 4m, 8m ... (max 30m) before trying the flip again.
    private var flipCooldownRounds = 0
    private var flipCooldown: TimeInterval { min(120 * pow(2, Double(flipCooldownRounds)), 30 * 60) }

    private func resetEpisodePacing() {
        pacing = MenuBarPacing()
        consecutiveFlipFailures = 0
        flipCooldownRounds = 0
    }

    private var didStartOnce = false
    /// Until then the icon is known to be on its way (after wake, or right after the user hid a Live
    /// Activity), so the first removal skips the settle delay.
    private var iconExpectedUntil: Date = .distantPast
    private var launchWindowEnds: Date = .distantPast

    /// The icon must stay on screen this long before an automatic attempt, so we don't race
    /// MenuBarAgent while it is still registering status items (e.g. right after login).
    private let iconSettleDelay: TimeInterval = 3

    private let loginSettleDelay: TimeInterval = 1.5
    private var restartPending = false
    private var connectedAgent: pid_t?
    private var replacementRetry: Task<Void, Never>?

    /// The log event can arrive before the process monitor reports the new PID.
    /// Wait briefly for it, then fall back to the PID if the log is missing.
    private func retryAfterReplacement(oldPID: pid_t) {
        replacementRetry?.cancel()
        replacementRetry = Task { @MainActor [weak self] in
            guard let self else { return }
            let deadline = self.uptime + 3
            while !Task.isCancelled && self.isRunning {
                let current = NSRunningApplication.runningApplications(
                    withBundleIdentifier: "com.apple.MenuBarAgent").first?.processIdentifier
                if let pid = current, pid != oldPID,
                   self.connectedAgent == pid || self.uptime >= deadline,
                   !self.isApplying && !self.isFlipping {
                    guard self.pacing.replacementReady(at: self.uptime) else { return }
                    self.removeIconIfVisible(manual: false)
                    return
                }
                if self.uptime >= deadline + 2 { return }
                try? await Task.sleep(for: .milliseconds(100))
            }
        }
    }

    private func requestRestart(manual: Bool) {
        guard !restartPending, isRunning || manual,
              let oldPID = NSRunningApplication.runningApplications(
                withBundleIdentifier: "com.apple.MenuBarAgent").first?.processIdentifier,
              manual || Self.takeAutomaticRestart() else { return }
        replacementRetry?.cancel()
        connectedAgent = nil
        restartPending = true
        consecutiveFlipFailures = 0
        pacing.restarted(at: uptime)
        let startedSession = currentSession
        Task { @MainActor [weak self] in
            let command = Process()
            command.executableURL = URL(fileURLWithPath: "/usr/bin/killall")
            command.arguments = ["MenuBarAgent"]
            command.standardError = FileHandle.nullDevice
            let replaced = await RestartMonitor.observe(command: command, oldPID: oldPID) {
                NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.MenuBarAgent")
                    .first?.processIdentifier
            }
            guard let self else { return }
            self.restartPending = false
            guard self.currentSession == startedSession, self.isRunning || manual else { return }
            if manual {
                self.removeIconIfVisible(manual: true)
            } else if replaced && Date() < self.launchWindowEnds {
                self.retryAfterReplacement(oldPID: oldPID)
            } else {
                self.ensureHidden()
            }
        }
    }

    /// Flip the live allowlist only after repeated AX hits on the target icon.
    private func removeIconIfVisible(manual: Bool) {
        guard isRunning || manual, hidesIcon else { return }
        guard AXIsProcessTrusted() else { return }
        guard !isFlipping else { return }
        if manual {
            consecutiveFlipFailures = 0
        } else if consecutiveFlipFailures >= 2,
                  Self.automaticRestartsRemaining == 0,
                  Date().timeIntervalSince(lastFlipAttempt) > flipCooldown {
            // Out of restarts: retry the flip on a long backoff (2m, 4m ... 30m).
            consecutiveFlipFailures = 0
            flipCooldownRounds += 1
        }
        // While a restart is pending or cooling down, keep trying live writes
        // on their own schedule. Exhausted budgets retain the long cooldown.
        guard manual || pacing.canFlip(at: uptime, pending: restartPending,
            remaining: Self.automaticRestartsRemaining, failures: consecutiveFlipFailures,
            limit: Self.flipsBeforeRestart) else { return }

        isFlipping = true
        let domain = controlCenterDomainPath
        let target = targetBundleID
        let inLaunchWindow = Date() < launchWindowEnds
        let firstLoginFlip = !manual && inLaunchWindow && lastFlipAttempt == .distantPast
        let waking = !manual && Date() < iconExpectedUntil
        // After wake, or after the user hides a Live Activity, the item can appear seconds later.
        // Keep watching for it, but shorten the first flip only. Failed attempts retain normal pacing.
        let signals = waking && consecutiveFlipFailures == 0 ? logWatcher?.signals : nil
        let wake = iconExpectedUntil.addingTimeInterval(-15)
        let normalSettle = inLaunchWindow ? loginSettleDelay : iconSettleDelay
        let settle = manual ? 0 : (waking ? 0.3 : normalSettle)
        let startedSession = currentSession

        workQueue.async { [weak self] in
            // A fresh registration plus an AX hit is enough after wake. Otherwise require 3 stable samples,
            // and continuously on screen for `settle` seconds (automatic attempts only).
            var lastState = IconState.unavailable
            var stable: CGRect?
            var prev: CGRect?
            var count = 0
            var firstSeen: Date?
            let deadline = Date().addingTimeInterval(waking ? 4 : (manual ? 6 : 1) + settle)
            while Date() < deadline {
                guard self?.currentSession == startedSession else { break }
                lastState = Self.iconState()
                if case .unavailable = lastState { Self.interruptAbsence() }
                if case .visible(let f) = lastState {
                    if signals?.registered(since: wake) == true {
                        stable = f
                        break
                    }
                    if firstSeen == nil { firstSeen = Date() }
                    if let p = prev, abs(p.midX - f.midX) < 1, abs(p.midY - f.midY) < 1 {
                        count += 1
                        if count >= 2, let firstSeen, Date().timeIntervalSince(firstSeen) >= settle {
                            stable = f; break
                        }
                    } else { count = 0 }
                    prev = f
                } else {
                    prev = nil; count = 0; firstSeen = nil
                    // Steady-state check: outside the launch window, an icon that's already
                    // hidden doesn't need the full settle window.
                    if !waking && !manual && !inLaunchWindow, case .hidden = lastState { break }
                }
                Thread.sleep(forTimeInterval: waking ? 0.1 : 0.15)
            }

            if self?.currentSession != startedSession {
                Task { @MainActor [weak self] in self?.isFlipping = false }
                return
            }

            var confirmedHidden = false
            if stable != nil {
                Self.noteIconVisible(inLaunchWindow: inLaunchWindow)
            } else if case .hidden = lastState {
                confirmedHidden = Self.noteIconAbsent()
            } else {
                Self.interruptAbsence()
            }

            var removed = false
            let attempted = stable != nil
            if attempted {
                // Live allowed -> disallowed transition. MenuBarAgent only unregisters the
                // icon's scene when it observes this change while running (no restart, no mouse).
                let waiter = signals?.arm()
                _ = Self.writeTrackedEntry(domainPath: domain, targetBundleID: target, allowed: true)
                if let waiter {
                    // This event covers the whole allowlist. Always verify removal via AX.
                    _ = waiter.wait(timeout: .now() + 0.5)
                } else {
                    Thread.sleep(forTimeInterval: 1.5)
                }
                _ = Self.writeTrackedEntry(domainPath: domain, targetBundleID: target, allowed: false)
                // Verify the icon actually went away.
                let verification: TimeInterval = firstLoginFlip ? 1.2 : 3
                let verifyDeadline = Date().addingTimeInterval(verification)
                while Date() < verifyDeadline {
                    guard self?.currentSession == startedSession else { break }
                    Thread.sleep(forTimeInterval: 0.3)
                    lastState = Self.iconState()
                    if case .hidden = lastState { removed = true; break }
                }
            }

            // A removal starts the hidden clock; it only counts once the icon stays away.
            if removed { confirmedHidden = Self.noteIconAbsent() }
            let observedVisibility = lastState.visible
            let sawHidden = confirmedHidden

            Task { @MainActor [weak self] in
                guard let self else { return }
                self.isFlipping = false
                guard self.currentSession == startedSession else { return }
                if sawHidden {
                    self.resetEpisodePacing()
                } else if attempted && !manual {
                    self.pacing.flipped(at: self.uptime)
                }
                if attempted {
                    self.lastFlipAttempt = Date()
                    // Only a confirmed absence clears the failure count.
                    self.consecutiveFlipFailures = removed ? 0 : self.consecutiveFlipFailures + 1
                    if removed { self.flipCooldownRounds = 0 }
                }
                if let observedVisibility { self.iconCurrentlyVisible = observedVisibility }
                // Recheck before escalating instead of waiting for the 15-second timer.
                if attempted && !removed && !manual && inLaunchWindow && !self.restartPending &&
                    Self.automaticRestartsRemaining > 0 && self.uptime >= self.pacing.restartAfter {
                    Task { @MainActor [weak self] in
                        try? await Task.sleep(for: .seconds(1))
                        guard let self, self.currentSession == startedSession else { return }
                        self.ensureHidden()
                    }
                }
            }
        }
    }

    private enum IconState {
        case unavailable, hidden, visible(CGRect)

        var visible: Bool? {
            switch self {
            case .visible: return true
            case .hidden: return false
            case .unavailable: return nil
            }
        }
    }

    private nonisolated static func interruptAbsence() {
        budget.withLock { $0.hiddenSince = nil }
    }

    private nonisolated static func iconState() -> IconState {
        guard let app = NSRunningApplication.runningApplications(
            withBundleIdentifier: "com.apple.accessibility.AXVisualSupportAgent"
        ).first else {
            return .unavailable
        }

        let axPID = app.processIdentifier
        let appEl = AXUIElementCreateApplication(axPID)
        AXUIElementSetMessagingTimeout(appEl, 0.2)

        var extrasRef: CFTypeRef?
        let extrasStatus = AXUIElementCopyAttributeValue(appEl, "AXExtrasMenuBar" as CFString, &extrasRef)
        guard extrasStatus == .success,
              let extrasRef,
              CFGetTypeID(extrasRef) == AXUIElementGetTypeID() else {
            return .unavailable
        }
        let extrasEl = extrasRef as! AXUIElement

        var childrenRef: CFTypeRef?
        let childrenStatus = AXUIElementCopyAttributeValue(extrasEl, kAXChildrenAttribute as CFString, &childrenRef)
        guard childrenStatus == .success,
              let children = childrenRef as? [AXUIElement] else {
            return .unavailable
        }

        let systemWide = AXUIElementCreateSystemWide()
        AXUIElementSetMessagingTimeout(systemWide, 0.2)

        var uncertain = false
        for child in children {
            guard let rect = axElementFrame(child), rect.width > 4, rect.height > 4 else {
                uncertain = true
                continue
            }

            // Confirm the menu bar (MenuBarAgent or AXVisualSupportAgent) is actually hit-testable there.
            var hitEl: AXUIElement?
            let err = AXUIElementCopyElementAtPosition(
                systemWide,
                Float(rect.midX),
                Float(rect.midY),
                &hitEl
            )
            if err == .success, let hitEl {
                var hitPID: pid_t = 0
                guard AXUIElementGetPid(hitEl, &hitPID) == .success, hitPID > 0 else {
                    uncertain = true
                    continue
                }
                if hitPID == axPID {
                    return .visible(rect)
                }
            } else {
                uncertain = true
            }
        }
        return uncertain ? .unavailable : .hidden
    }

    private nonisolated static func axElementFrame(_ element: AXUIElement) -> CGRect? {
        var posRef: CFTypeRef?
        var sizeRef: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, kAXPositionAttribute as CFString, &posRef) == .success,
              AXUIElementCopyAttributeValue(element, kAXSizeAttribute as CFString, &sizeRef) == .success,
              let posRef, let sizeRef,
              CFGetTypeID(posRef) == AXValueGetTypeID(),
              CFGetTypeID(sizeRef) == AXValueGetTypeID() else {
            return nil
        }
        var pos = CGPoint.zero
        var size = CGSize.zero
        AXValueGetValue(posRef as! AXValue, .cgPoint, &pos)
        AXValueGetValue(sizeRef as! AXValue, .cgSize, &size)
        return CGRect(origin: pos, size: size)
    }

    // MARK: - Observers

    private func installObservers() {
        removeObservers()
        let nc = NSWorkspace.shared.notificationCenter

        workspaceObservers.append(
            nc.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in
                Task { @MainActor [weak self] in
                    guard let self, self.isRunning else { return }
                    self.expectIcon()
                    self.ensureHidden()
                    let startedSession = self.currentSession
                    try? await Task.sleep(for: .seconds(5))
                    guard self.currentSession == startedSession else { return }
                    self.ensureHidden()
                }
            }
        )

        workspaceObservers.append(
            nc.addObserver(forName: NSWorkspace.didLaunchApplicationNotification, object: nil, queue: .main) { [weak self] note in
                let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
                let bid = app?.bundleIdentifier ?? ""
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    ProtectionOverrideManager.applyInBackground()
                    if bid == "com.apple.MenuBarAgent" || bid == self.targetBundleID {
                        try? await Task.sleep(for: .seconds(1))
                        self.ensureHidden(forceRestart: false)
                    }
                }
            }
        )
    }

    private func removeObservers() {
        let nc = NSWorkspace.shared.notificationCenter
        for obs in workspaceObservers {
            nc.removeObserver(obs)
        }
        workspaceObservers.removeAll()
    }

    // MARK: - Plist Manipulation (background queue)

    private enum ApplyResult {
        case alreadyApplied
        case applied
        var changed: Bool {
            if case .applied = self { return true }
            return false
        }
        case failed(String)
        /// The list is in a format Disbar doesn't recognise, as after a macOS update.
        case unsupported(String)
    }

    private nonisolated static func applyIfNeeded(
        domainPath: String,
        targetBundleID: String,
        statusItemKey: String
    ) -> ApplyResult {
        let entries: [Any]
        do {
            entries = try readTrackedArray(domainPath: domainPath)
        } catch MenuReadError.unavailable {
            return .failed("Could not read Control Center preferences. Check Disbar’s access to its settings files.")
        } catch {
            return .unsupported("Could not parse trackedApplications.")
        }

        var didChange = false
        for scope in VisibilityScope.allCases {
            let host = scope.host
            guard CFPreferencesSynchronize(targetBundleID as CFString, kCFPreferencesCurrentUser, host) else {
                return .failed("Could not read AXVisualSupportAgent preferences.")
            }
            let raw = CFPreferencesCopyValue(statusItemKey as CFString, targetBundleID as CFString,
                                             kCFPreferencesCurrentUser, host)
            guard raw == nil || raw is Bool else { return .unsupported("Unknown menu visibility value.") }
            if raw as? Bool == false { continue }
            let defaults = UserDefaults.standard
            if defaults.object(forKey: scope.backup) == nil {
                defaults.set(raw == nil ? "missing" : "1", forKey: scope.backup)
            }
            guard writePreference(false, key: statusItemKey, domain: targetBundleID, host: host) else {
                return .failed("Could not write AXVisualSupportAgent preferences.")
            }
            didChange = true
        }

        if let index = entryIndex(entries, target: targetBundleID),
           let value = entries[index + 1] as? [String: Any], value["isAllowed"] as? Bool == false {
            return didChange ? .applied : .alreadyApplied
        }
        guard updateTrackedEntry(entries, domain: domainPath, target: targetBundleID, allowed: false) else {
            return .failed("Could not update trackedApplications.")
        }
        return .applied
    }

    private enum VisibilityScope: CaseIterable {
        case current, any

        var host: CFString {
            self == .current ? kCFPreferencesCurrentHost : kCFPreferencesAnyHost
        }

        var backup: String {
            self == .current ? visibleBackup : anyHostBackup
        }
    }

    private nonisolated static func writePreference(_ value: Any?, key: String, domain: String, host: CFString) -> Bool {
        CFPreferencesSetValue(key as CFString, value as CFPropertyList?, domain as CFString,
                              kCFPreferencesCurrentUser, host)
        return CFPreferencesSynchronize(domain as CFString, kCFPreferencesCurrentUser, host)
    }

    private enum MenuReadError: Error { case unavailable, malformed }

    private nonisolated static func readTrackedArray(domainPath: String) throws -> [Any] {
        let domain = domainPath as CFString
        guard CFPreferencesSynchronize(domain, kCFPreferencesCurrentUser, kCFPreferencesAnyHost) else {
            throw MenuReadError.unavailable
        }
        guard let raw = CFPreferencesCopyValue("trackedApplications" as CFString, domain,
                                               kCFPreferencesCurrentUser, kCFPreferencesAnyHost) else {
            // An inaccessible domain must never be treated as an empty allowlist.
            guard let keys = CFPreferencesCopyKeyList(domain, kCFPreferencesCurrentUser, kCFPreferencesAnyHost),
                  CFArrayGetCount(keys) > 0 else { throw MenuReadError.unavailable }
            return []
        }
        guard let data = raw as? Data,
              let entries = (try? PropertyListSerialization.propertyList(from: data, format: nil)) as? [Any],
              entries.count.isMultiple(of: 2) else { throw MenuReadError.malformed }
        return entries
    }

    private nonisolated static func entryIndex(_ entries: [Any], target: String) -> Int? {
        stride(from: 0, to: entries.count, by: 2).first { bundleID(fromKey: entries[$0]) == target }
    }

    private nonisolated static func writeTrackedEntry(domainPath: String, targetBundleID: String, allowed: Bool) -> Bool {
        guard let entries = try? readTrackedArray(domainPath: domainPath) else { return false }
        return updateTrackedEntry(entries, domain: domainPath, target: targetBundleID, allowed: allowed)
    }

    private nonisolated static func updateTrackedEntry(_ entries: [Any], domain: String, target: String, allowed: Bool) -> Bool {
        var updated = entries
        if let index = entryIndex(entries, target: target) {
            guard var value = entries[index + 1] as? [String: Any] else { return false }
            value["isAllowed"] = allowed
            updated[index + 1] = value
        } else {
            let key = ["bundle": ["_0": target]]
            let value: [String: Any] = ["isAllowed": allowed, "location": key, "menuItemLocations": [key]]
            updated.insert(contentsOf: [key, value], at: 0)
        }
        saveTrackedEntry(entries, target: target)
        return writeTrackedArray(updated, domain: domain)
    }

    private nonisolated static func writeTrackedArray(_ entries: [Any], domain: String) -> Bool {
        guard let data = try? PropertyListSerialization.data(fromPropertyList: entries, format: .binary, options: 0) else {
            return false
        }
        return writePreference(data, key: "trackedApplications", domain: domain, host: kCFPreferencesAnyHost)
    }

    private nonisolated static let anyHostBackup = "originalMenuVisibilityAnyHost"
    private nonisolated static let visibleBackup = "originalMenuVisibility"
    private nonisolated static let trackedBackup = "originalTrackedEntry"

    // Preserve the whole key/value pair, including fields unknown to Disbar.
    private nonisolated static func saveTrackedEntry(_ entries: [Any], target: String) {
        let defaults = UserDefaults.standard
        guard defaults.object(forKey: trackedBackup) == nil else { return }
        let index = entryIndex(entries, target: target)
        let pair: [Any] = index.map { [entries[$0], entries[$0 + 1]] } ?? []
        defaults.set(pair, forKey: trackedBackup)
    }

    private nonisolated static func restoreMenu(domain: String, target: String, key: String) -> Bool {
        let defaults = UserDefaults.standard
        let pair = defaults.array(forKey: trackedBackup)
        if let pair {
            guard var entries = try? readTrackedArray(domainPath: domain),
                  pair.isEmpty || pair.count == 2 else { return false }
            if let index = entryIndex(entries, target: target) {
                entries.replaceSubrange(index..<(index + 2), with: pair)
            } else {
                entries.insert(contentsOf: pair, at: 0)
            }
            guard writeTrackedArray(entries, domain: domain) else { return false }
            defaults.removeObject(forKey: trackedBackup)
        }
        for scope in VisibilityScope.allCases {
            guard let original = defaults.string(forKey: scope.backup) else { continue }
            let value: Bool? = original == "missing" ? nil : original == "1"
            guard writePreference(value, key: key, domain: target, host: scope.host) else { return false }
            defaults.removeObject(forKey: scope.backup)
        }
        return true
    }

    private nonisolated static func bundleID(fromKey key: Any) -> String? {
        guard let dict = key as? [String: Any],
              let bundle = dict["bundle"] as? [String: Any],
              let id = bundle["_0"] as? String else {
            return nil
        }
        return id
    }

    // MARK: - Subprocess Helpers

    @discardableResult
    private nonisolated static func runProcess(_ path: String, arguments: [String]) -> Int32 {
        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: path)
        proc.arguments = arguments
        proc.standardOutput = FileHandle.nullDevice
        proc.standardError = FileHandle.nullDevice
        do {
            try proc.run()
            proc.waitUntilExit()
            return proc.terminationStatus
        } catch {
            return -1
        }
    }

    #if DISBAR_TEST
    private nonisolated static func runProcessData(_ path: String, arguments: [String]) -> Data? {
        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: path)
        proc.arguments = arguments
        let outPipe = Pipe()
        proc.standardOutput = outPipe
        proc.standardError = FileHandle.nullDevice
        do {
            try proc.run()
            let data = outPipe.fileHandleForReading.readDataToEndOfFile()
            proc.waitUntilExit()
            return proc.terminationStatus == 0 ? data : nil
        } catch {
            return nil
        }
    }

    private nonisolated static func runProcessOutput(_ path: String, arguments: [String]) -> String? {
        guard let data = runProcessData(path, arguments: arguments) else { return nil }
        return String(data: data, encoding: .utf8)
    }
    #endif
}
