import AppKit
import ApplicationServices
import Observation
import SwiftUI
import UniformTypeIdentifiers

/// Everything the Disbar window shows, kept fresh while the window is open.
@MainActor
@Observable
final class AppModel {
    private(set) var clients: [DetectedClient] = [] {
        didSet { extendListOrder() }
    }
    /// The Selected Apps order, kept while the window is open so rows don't move under the pointer
    /// as apps use Protection Override. Apps that show up meanwhile go last.
    @ObservationIgnored private var listOrder: [String: Int] = [:]
    /// Pending optimistic switch writes, so an earlier background snapshot doesn't flip a switch back.
    @ObservationIgnored private var pendingHidden: [String: (hidden: Bool, token: UInt64)] = [:]
    @ObservationIgnored private var writeToken: UInt64 = 0
    @ObservationIgnored private var iconCache: [String: NSImage] = [:]
    private(set) var mode = ProtectionOverrideManager.mode
    private(set) var showsMenuBarIcon = !MenuBarHidingManager.shared.hidesMenuBarIcon
    private(set) var iconForUntrustedApps = MenuBarHidingManager.shared.showsIconForUntrustedApps
    /// Trusted Apps for the menu bar icon. For the Live Activity, trust is each app's hidden flag.
    private(set) var trustedIDs = TrustStore.trusted
    private(set) var savedAudience = IndicatorAudience.saved
    /// Untrusted apps using Protection Override right now, refreshed with the client list.
    private(set) var untrustedInControl: [DetectedClient] = []
    /// While trust is being written to the Live Activity, show `trustedIDs` instead of half-written flags.
    private(set) var trustPushPending = false
    @ObservationIgnored private var trustPushGeneration = 0
    @ObservationIgnored private var clientsLoaded = false

    /// Whether the menu bar matches the setting: the icon should be hidden but is on screen.
    enum IconCheck: Equatable {
        case matches
        /// Disbar is still removing it.
        case hiding
        /// Disbar ran out of automatic attempts for now.
        case failed
    }
    private(set) var iconCheck = IconCheck.matches
    /// A change from the window is still being written or the menu bar is still being restored.
    private(set) var isApplyingChange = false
    @ObservationIgnored private var changeGeneration = 0
    private(set) var openAtLogin = LoginItemManager.isEnabled
    private(set) var loginNeedsApproval = LoginItemManager.needsApproval
    private(set) var controlCenterAccess = FileAccess.controlCenterReadable()
    /// Starts as a guess (one grant usually comes with the other), replaced by the real check in refresh().
    private(set) var preferencesAccess = FileAccess.controlCenterReadable()
    private(set) var protectionOverrideAllowed = AXIsProcessTrusted()
    private(set) var menuBarError: String?
    private(set) var isUnsupported = false
    private(set) var removedClients = ProtectionOverrideManager.removedClients
    private(set) var hidesRecordingPill = false
    private(set) var recordingPillReadable = true
    private(set) var recordingPillFailed = false
    /// Changes still being saved: a state read before them must not flip the switch back.
    @ObservationIgnored private var recordingPillWrites = 0

    var hideNewApps = UserDefaults.standard.bool(forKey: ProtectionOverrideManager.hideNewAppsKey) {
        didSet {
            UserDefaults.standard.set(hideNewApps, forKey: ProtectionOverrideManager.hideNewAppsKey)
        }
    }

    // MARK: - Indicator

    /// The picture picker's choice, derived from the stored Live Activity and menu bar icon settings.
    var indicator: Indicator {
        switch mode {
        case .shown, .selectedApps: .liveActivity
        case .allApps: showsMenuBarIcon || iconForUntrustedApps ? .menuBarIcon : .none
        }
    }

    /// "Show it for". While the indicator is None it's hidden, and the last choice is kept.
    var audience: IndicatorAudience {
        switch (indicator, mode) {
        case (.none, _): savedAudience
        case (.liveActivity, .selectedApps): .untrustedApps
        case (.liveActivity, _): .allApps
        case (.menuBarIcon, _): iconForUntrustedApps ? .untrustedApps : .allApps
        }
    }

    var showsTrustedApps: Bool { indicator != .none && audience == .untrustedApps }

    func setIndicator(_ new: Indicator) { apply(new, audience) }

    func setAudience(_ new: IndicatorAudience) { apply(indicator, new) }

    /// Maps the choice onto Disbar's settings:
    /// - None: Live Activity hidden for all apps, icon hidden.
    /// - Menu Bar Icon, All Apps: Live Activity hidden for all apps, icon shown.
    /// - Menu Bar Icon, Untrusted Apps: Live Activity hidden for all apps, icon shown only while an
    ///   untrusted app is in control.
    /// - Live Activity, All Apps: Disbar leaves both alone.
    /// - Live Activity, Untrusted Apps: Live Activity hidden for trusted apps, icon hidden.
    func apply(_ newIndicator: Indicator, _ newAudience: IndicatorAudience) {
        if newIndicator != .none {
            IndicatorAudience.saved = newAudience
            update(\.savedAudience, to: newAudience)
        }
        let untrusted = newIndicator != .none && newAudience == .untrustedApps
        if untrusted {
            // The list mirrors the Live Activity flags while that mode is on (applyClients). Before the
            // first load, or for someone upgrading from Selected Apps, read the flags from disk.
            if mode == .selectedApps && !trustPushPending && (!clientsLoaded || !TrustStore.hasTrusted) {
                seedTrustFromHiddenFlags()
            } else if !TrustStore.hasTrusted {
                TrustStore.trusted = []
            }
            if newIndicator == .menuBarIcon {
                TrustStore.seen = TrustStore.seen.union(clients.map(\.id))
            }
            update(\.trustedIDs, to: TrustStore.trusted)
        }

        let iconForUntrusted = newIndicator == .menuBarIcon && newAudience == .untrustedApps
        let newMode: LiveActivityMode
        let showsIcon: Bool
        switch (newIndicator, newAudience) {
        case (.none, _): (newMode, showsIcon) = (.allApps, false)
        case (.menuBarIcon, .allApps): (newMode, showsIcon) = (.allApps, true)
        case (.menuBarIcon, .untrustedApps): (newMode, showsIcon) = (.allApps, false)
        case (.liveActivity, .allApps): (newMode, showsIcon) = (.shown, true)
        case (.liveActivity, .untrustedApps): (newMode, showsIcon) = (.selectedApps, false)
        }

        // Write in the order that never passes through a state neither choice wants: showing the icon
        // goes first, so leaving Untrusted Apps for All Apps doesn't hide the icon and then restore it.
        if showsIcon && !showsMenuBarIcon { setShowsMenuBarIcon(true) }
        update(\.iconForUntrustedApps, to: iconForUntrusted)
        MenuBarHidingManager.shared.showsIconForUntrustedApps = iconForUntrusted
        if mode != newMode {
            setMode(newMode)
            if newMode == .selectedApps { pushTrustToLiveActivity() }
        }
        if showsMenuBarIcon != showsIcon { setShowsMenuBarIcon(showsIcon) }
        refreshUntrustedInControl()
        confirmChange()
    }

    /// Right after a change the status matters most: say it's applying until Disbar's writes and any
    /// menu bar restore finish, then look at the menu bar every half second for a few seconds.
    private func confirmChange() {
        changeGeneration += 1
        let generation = changeGeneration
        update(\.isApplyingChange, to: true, animated: true)
        update(\.iconCheck, to: .matches, animated: true)
        Task { [weak self] in
            await withCheckedContinuation { continuation in
                ProtectionOverrideManager.afterPendingWrites { continuation.resume() }
            }
            let hider = ControlCenterMenuBarHider.shared
            var waited = 0
            while hider.isRestoring && waited < 100 {
                try? await Task.sleep(for: .milliseconds(100))
                waited += 1
            }
            guard let self, self.changeGeneration == generation else { return }
            self.refresh()
            self.update(\.isApplyingChange, to: false, animated: true)
            for _ in 0..<16 {
                await self.checkIconOnScreen()
                try? await Task.sleep(for: .milliseconds(500))
                guard self.changeGeneration == generation else { return }
            }
        }
    }

    /// Trust becomes the saved Live Activity flags. The read runs on the write queue, so it sees every
    /// switch change queued before it, and finishes before the mode change `apply` queues next.
    /// A failed read, or trust changed in the window meanwhile, keeps the trust Disbar has.
    private func seedTrustFromHiddenFlags() {
        let before = TrustStore.trusted
        let removed = removedClients
        ProtectionOverrideManager.loadPersistedHiddenClients { [weak self] hidden in
            guard let self, let hidden, TrustStore.trusted == before else { return }
            let me = Bundle.main.bundleIdentifier
            TrustStore.trusted = Set(hidden.filter { $0 != me && !removed.contains($0) })
            self.update(\.trustedIDs, to: TrustStore.trusted)
            self.refreshUntrustedInControl()
        }
    }

    /// Live Activity for untrusted apps: hide it for trusted apps and show it for the rest. Until the
    /// write finishes, the list shows `trustedIDs` and doesn't mirror the half-written flags.
    private func pushTrustToLiveActivity() {
        trustPushGeneration += 1
        let generation = trustPushGeneration
        trustPushPending = true
        ProtectionOverrideManager.applyTrustInBackground(TrustStore.trusted) { [weak self] fetched in
            // A newer push is on its way: its result is the one to show.
            guard let self, self.trustPushGeneration == generation else { return }
            self.trustPushPending = false
            self.applyClients(fetched)
        }
    }

    func isTrusted(_ client: DetectedClient) -> Bool {
        mode == .selectedApps && !trustPushPending ? client.isLiveActivityHidden : trustedIDs.contains(client.id)
    }

    func setTrusted(_ trusted: Bool, for client: DetectedClient) {
        TrustStore.setTrusted(trusted, client.id)
        update(\.trustedIDs, to: TrustStore.trusted)
        if mode == .selectedApps {
            setHidden(trusted, for: client)
        } else {
            MenuBarHidingManager.shared.evaluateUntrusted()
        }
        refreshUntrustedInControl()
    }

    /// Recomputes `untrustedInControl`. For the menu bar icon it's whatever MenuBarHidingManager
    /// last found, so the window agrees with the icon.
    private func refreshUntrustedInControl() {
        let result: [DetectedClient]
        if !showsTrustedApps {
            result = []
        } else if indicator == .menuBarIcon {
            let ids = Set(MenuBarHidingManager.shared.untrustedInControl)
            result = listedClients.filter { ids.contains($0.id) && !isTrusted($0) }
        } else {
            let now = Date()
            let tapOwners = Set(ProtectionOverrideManager.activeModifyingTapBundleIDs())
            result = listedClients.filter { !isTrusted($0) && TrustStore.isInControl($0, now: now, tapOwners: tapOwners) }
        }
        update(\.untrustedInControl, to: result, animated: true)
    }

    // MARK: - Derived state

    enum Access { case full, partial, none }

    var access: Access {
        switch (controlCenterAccess, preferencesAccess) {
        case (true, true): .full
        case (false, false): .none
        default: .partial
        }
    }

    var hasAnyAccess: Bool { access != .none }

    /// Whether Live Activity hiding is both selected and supported on this macOS.
    var hidesLiveActivity: Bool {
        mode.hides && ProtectionOverrideManager.isPrivateAPIAvailable
    }

    /// Whether Disbar hides at least one supported indicator, so it keeps running after closing the window.
    var wantsAnyHiding: Bool {
        hidesLiveActivity || !showsMenuBarIcon
    }

    func icon(for client: DetectedClient) -> NSImage {
        let key = client.bundlePath ?? client.id
        if let cached = iconCache[key] { return cached }
        let workspace = NSWorkspace.shared
        let image: NSImage
        if let path = client.bundlePath {
            image = workspace.icon(forFile: path)
        } else if client.id.hasPrefix("/") {
            image = workspace.icon(forFile: client.id)
        } else if let url = workspace.urlForApplication(withBundleIdentifier: client.id) {
            image = workspace.icon(forFile: url.path)
        } else {
            image = workspace.icon(for: .application)
        }
        iconCache[key] = image
        return image
    }

    /// Apps in the Selected Apps list: everything that uses Protection Override, except Disbar and
    /// apps removed with the minus button, most recently used first as of when the window opened.
    var listedClients: [DetectedClient] {
        let me = Bundle.main.bundleIdentifier
        return clients
            .filter { $0.id != me && !removedClients.contains($0.id) }
            .sorted { (listOrder[$0.id] ?? .max) < (listOrder[$1.id] ?? .max) }
    }

    private func extendListOrder() {
        let newClients = clients
            .filter { listOrder[$0.id] == nil }
            .sorted { ($0.lastUsed ?? .distantPast, $1.displayName) > ($1.lastUsed ?? .distantPast, $0.displayName) }
        for client in newClients { listOrder[client.id] = listOrder.count }
    }

    /// Called when the window closes, so the next time it opens the list is sorted by recent use again.
    func resetListOrder() {
        listOrder = [:]
        extendListOrder()
    }

    var hiddenCount: Int { listedClients.filter(\.isLiveActivityHidden).count }

    // MARK: - Actions

    func completeOnboarding() {
        MenuBarHidingManager.shared.hasCompletedOnboarding = true
        AccessRelauncher.consumeResume()
        AccessRelauncher.disarm()
        MenuBarHidingManager.shared.startIfActive()
    }

    func retryMenuBarAction() {
        MenuBarHidingManager.shared.retryIconChange()
    }

    func setMode(_ newMode: LiveActivityMode) {
        update(\.mode, to: newMode)
        ProtectionOverrideManager.setModeInBackground(newMode) { [weak self] clients in
            guard let self else { return }
            self.applyClients(clients)
            let updatedMode = ProtectionOverrideManager.mode
            self.update(\.mode, to: updatedMode)
            let removed = ProtectionOverrideManager.removedClients
            self.update(\.removedClients, to: removed)
            if newMode.hides {
                MenuBarHidingManager.shared.startExpectingIcon()
            } else {
                MenuBarHidingManager.shared.startIfActive()
            }
        }
        let removed = ProtectionOverrideManager.removedClients
        update(\.removedClients, to: removed)
    }

    func setShowsMenuBarIcon(_ shows: Bool) {
        update(\.showsMenuBarIcon, to: shows)
        MenuBarHidingManager.shared.hidesMenuBarIcon = !shows
    }

    func setHidesRecordingPill(_ hides: Bool) {
        update(\.hidesRecordingPill, to: hides, animated: true)
        recordingPillWrites += 1
        ScreenRecordingPill.setHiddenInBackground(hides) { [weak self] saved in
            guard let self else { return }
            self.recordingPillWrites -= 1
            self.update(\.recordingPillFailed, to: !saved)
            self.refreshRecordingPill()
        }
    }

    private func refreshRecordingPill() {
        ScreenRecordingPill.load { [weak self] hidden in
            guard let self, self.recordingPillWrites == 0 else { return }
            self.update(\.recordingPillReadable, to: hidden != nil)
            self.update(\.hidesRecordingPill, to: hidden ?? false, animated: true)
        }
    }

    func setOpenAtLogin(_ enabled: Bool) {
        LoginItemManager.setEnabled(enabled)
        let status = LoginItemManager.status
        let isEnabled = status == .enabled
        let needsApproval = status == .requiresApproval
        update(\.openAtLogin, to: isEnabled)
        update(\.loginNeedsApproval, to: needsApproval)
    }

    func setHidden(_ hidden: Bool, for client: DetectedClient) {
        writeToken &+= 1
        let token = writeToken
        pendingHidden[client.id] = (hidden, token)
        if let index = clients.firstIndex(where: { $0.id == client.id }),
           clients[index].isLiveActivityHidden != hidden {
            clients[index].isLiveActivityHidden = hidden
        }
        ProtectionOverrideManager.setHiddenInBackground(hidden, forClients: [client.id]) { [weak self] fetched in
            guard let self else { return }
            if self.pendingHidden[client.id]?.token == token {
                self.pendingHidden.removeValue(forKey: client.id)
            }
            self.applyClients(fetched)
            if hidden { MenuBarHidingManager.shared.startExpectingIcon() }
        }
    }

    /// The plus button: choose an app to trust (its Live Activity is hidden).
    func addApp() {
        let panel = NSOpenPanel()
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.allowedContentTypes = [.application]
        panel.allowsMultipleSelection = false
        panel.prompt = "Add"
        panel.message = "Choose an app to trust. Trusted apps never show an indicator."
        guard panel.runModal() == .OK, let url = panel.url,
              let bundleID = Bundle(url: url)?.bundleIdentifier else { return }
        TrustStore.setTrusted(true, bundleID)
        update(\.trustedIDs, to: TrustStore.trusted)
        MenuBarHidingManager.shared.evaluateUntrusted()
        ProtectionOverrideManager.addInBackground(clientID: bundleID) { [weak self] fetched in
            guard let self else { return }
            self.applyClients(fetched)
            let removed = ProtectionOverrideManager.removedClients
            self.update(\.removedClients, to: removed)
        }
    }

    /// The minus button: take an app off the list and show its Live Activity again.
    func remove(_ client: DetectedClient) {
        ProtectionOverrideManager.removeInBackground(clientID: client.id) { [weak self] fetched in
            guard let self else { return }
            self.applyClients(fetched)
            let removed = ProtectionOverrideManager.removedClients
            self.update(\.removedClients, to: removed)
        }
    }

    private func applyClients(_ fetched: [DetectedClient]) {
        let merged: [DetectedClient]
        if pendingHidden.isEmpty {
            merged = fetched
        } else {
            merged = fetched.map { client in
                guard let pending = pendingHidden[client.id] else { return client }
                var copy = client
                copy.isLiveActivityHidden = pending.hidden
                return copy
            }
        }
        update(\.clients, to: merged)
        clientsLoaded = true
        if mode == .selectedApps && !trustPushPending {
            // Live Activity for untrusted apps: trust is the hidden flag; mirror it for switching.
            let trusted = Set(listedClients.filter(\.isLiveActivityHidden).map(\.id))
            if TrustStore.trusted != trusted { TrustStore.trusted = trusted }
            update(\.trustedIDs, to: trusted)
        }
        refreshUntrustedInControl()
    }

    /// The locations Disbar can't use yet.
    var missingAccess: [FileAccess.Location] {
        var missing: [FileAccess.Location] = []
        if !controlCenterAccess { missing.append(.controlCenter) }
        if !preferencesAccess { missing.append(.universalAccess) }
        return missing
    }

    /// Asks for each missing location in an Open panel, then checks again right away.
    func allowAccess(_ locations: [FileAccess.Location]? = nil) {
        FileAccess.request(locations ?? missingAccess)
        Task { await refreshAccess(maxAge: 0) }
    }

    // MARK: - Refreshing

    func refresh() {
        ProtectionOverrideManager.loadDetectedClients { [weak self] clients in
            guard let self else { return }
            self.applyClients(clients)
            let removed = ProtectionOverrideManager.removedClients
            self.update(\.removedClients, to: removed)
        }
        refreshRecordingPill()
        let currentMode = ProtectionOverrideManager.mode
        update(\.mode, to: currentMode)
        let showsIcon = !MenuBarHidingManager.shared.hidesMenuBarIcon
        update(\.showsMenuBarIcon, to: showsIcon)
        update(\.iconForUntrustedApps, to: MenuBarHidingManager.shared.showsIconForUntrustedApps)
        if mode != .selectedApps { update(\.trustedIDs, to: TrustStore.trusted) }
        refreshUntrustedInControl()
        let loginStatus = LoginItemManager.status
        let isEnabled = loginStatus == .enabled
        update(\.openAtLogin, to: isEnabled)
        let needsApproval = loginStatus == .requiresApproval
        update(\.loginNeedsApproval, to: needsApproval)
        let allowed = AXIsProcessTrusted()
        update(\.protectionOverrideAllowed, to: allowed)
        let error = MenuBarHidingManager.shared.statusError
        update(\.menuBarError, to: error, animated: true)
        let unsupported = ControlCenterMenuBarHider.shared.isUnsupported
        update(\.isUnsupported, to: unsupported)
        Task { await refreshAccess() }
    }

    private func refreshAccess(maxAge: TimeInterval? = nil) async {
        // The Preferences check writes a throwaway key, so repeat it often only while access is missing.
        let maxAge = maxAge ?? (preferencesAccess ? 30 : 3)
        let (controlCenter, preferences) = await Task.detached(priority: .utility) {
            (FileAccess.controlCenterReadable(), FileAccess.preferencesWritable(maxAge: maxAge))
        }.value
        let gained = (controlCenter && !controlCenterAccess) || (preferences && !preferencesAccess)
        update(\.controlCenterAccess, to: controlCenter)
        update(\.preferencesAccess, to: preferences)
        // Access was just granted: apply right away, no Quit & Reopen needed.
        if gained { MenuBarHidingManager.shared.startIfActive() }
        if gained && controlCenter && preferences {
            NotificationCenter.default.post(name: .disbarAccessGranted, object: nil)
        }
    }

    /// Looks at the menu bar (needs Protection Override permission), so the window never says the
    /// icon is hidden while it's on screen. Without it, reports what the log-based fallback is doing.
    private func checkIconOnScreen() async {
        let manager = MenuBarHidingManager.shared
        guard manager.isActive, manager.effectiveHidesIcon else {
            update(\.iconCheck, to: .matches, animated: true)
            return
        }
        guard protectionOverrideAllowed else {
            let hider = ControlCenterMenuBarHider.shared
            update(\.iconCheck, to: hider.hasGivenUpOnIcon ? .failed : (hider.isFallbackHiding ? .hiding : .matches), animated: true)
            return
        }
        let visible = await Task.detached(priority: .utility) {
            ControlCenterMenuBarHider.isIconVisibleNow()
        }.value
        // The setting may have changed while checking.
        guard visible == true, manager.effectiveHidesIcon else {
            update(\.iconCheck, to: .matches, animated: true)
            return
        }
        update(\.iconCheck, to: ControlCenterMenuBarHider.shared.hasGivenUpOnIcon ? .failed : .hiding, animated: true)
    }

    /// Polls while the window is open, so granting access shows up right away.
    func monitor() async {
        refresh()
        var tick = 0
        while (try? await Task.sleep(for: .seconds(1))) != nil {
            tick += 1
            let allowed = AXIsProcessTrusted()
            let gained = allowed && !protectionOverrideAllowed
            update(\.protectionOverrideAllowed, to: allowed)
            // Switch from the log-based fallback to checking the menu bar right away.
            if gained { MenuBarHidingManager.shared.startIfActive() }
            let error = MenuBarHidingManager.shared.statusError
            update(\.menuBarError, to: error, animated: true)
            let unsupported = ControlCenterMenuBarHider.shared.isUnsupported
            update(\.isUnsupported, to: unsupported)
            if tick.isMultiple(of: 3) { refresh() }
            if tick.isMultiple(of: 2) { await checkIconOnScreen() }
        }
    }

    /// `@Observable` notifies on every write, even an unchanged one, so skip those to avoid
    /// redrawing the window on each poll.
    /// Sets a value only if it changed. `animated` is for values the status header shows, so the
    /// Form animates the header's row when its message or action changes.
    private func update<Value: Equatable>(_ keyPath: ReferenceWritableKeyPath<AppModel, Value>, to value: Value,
                                          animated: Bool = false) {
        guard self[keyPath: keyPath] != value else { return }
        if animated {
            withAnimation { self[keyPath: keyPath] = value }
        } else {
            self[keyPath: keyPath] = value
        }
    }
}
