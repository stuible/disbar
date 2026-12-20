import AppKit
import ApplicationServices
import Observation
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
    private(set) var mode = ProtectionOverrideManager.mode
    private(set) var showsMenuBarIcon = !MenuBarHidingManager.shared.hidesMenuBarIcon
    private(set) var openAtLogin = LoginItemManager.isEnabled
    private(set) var loginNeedsApproval = LoginItemManager.needsApproval
    private(set) var controlCenterAccess = FileAccess.controlCenterReadable()
    /// Starts as a guess (one grant usually comes with the other), replaced by the real check in refresh().
    private(set) var preferencesAccess = FileAccess.controlCenterReadable()
    private(set) var protectionOverrideAllowed = AXIsProcessTrusted()
    private(set) var menuBarError: String?
    private(set) var isUnsupported = false
    private(set) var removedClients = ProtectionOverrideManager.removedClients
    private(set) var showsIconForNewApps = MenuBarHidingManager.shared.showsIconForNewApps

    var hideNewApps = UserDefaults.standard.bool(forKey: ProtectionOverrideManager.hideNewAppsKey) {
        didSet {
            UserDefaults.standard.set(hideNewApps, forKey: ProtectionOverrideManager.hideNewAppsKey)
        }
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

    /// Apps the user hasn't approved that are using Protection Override, which bring the icon back.
    var newApps: [DetectedClient] { MenuBarHidingManager.shared.newApps(in: clients) }

    var hiddenCount: Int { listedClients.filter(\.isLiveActivityHidden).count }

    // MARK: - Actions

    func setMode(_ newMode: LiveActivityMode) {
        mode = newMode
        ProtectionOverrideManager.setModeInBackground(newMode) { [weak self] clients in
            self?.clients = clients
            self?.mode = ProtectionOverrideManager.mode
            if newMode.hides {
                MenuBarHidingManager.shared.startExpectingIcon()
            } else {
                MenuBarHidingManager.shared.startIfActive()
            }
        }
    }

    func setShowsMenuBarIcon(_ shows: Bool) {
        showsMenuBarIcon = shows
        MenuBarHidingManager.shared.hidesMenuBarIcon = !shows
    }

    func setShowsIconForNewApps(_ shows: Bool) {
        MenuBarHidingManager.shared.showsIconForNewApps = shows
        showsIconForNewApps = MenuBarHidingManager.shared.showsIconForNewApps
        refresh()
    }

    func approve(_ client: DetectedClient) {
        MenuBarHidingManager.shared.approve(client.id)
        refresh()
    }

    func setOpenAtLogin(_ enabled: Bool) {
        LoginItemManager.setEnabled(enabled)
        openAtLogin = LoginItemManager.isEnabled
        loginNeedsApproval = LoginItemManager.needsApproval
    }

    func setHidden(_ hidden: Bool, for client: DetectedClient) {
        if let index = clients.firstIndex(where: { $0.id == client.id }) {
            clients[index].isLiveActivityHidden = hidden
        }
        ProtectionOverrideManager.setHiddenInBackground(hidden, forClients: [client.id]) { [weak self] in
            self?.clients = $0
            if hidden { MenuBarHidingManager.shared.startExpectingIcon() }
        }
    }

    /// The plus button: choose an app whose Live Activity should be hidden.
    func addApp() {
        let panel = NSOpenPanel()
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.allowedContentTypes = [.application]
        panel.allowsMultipleSelection = false
        panel.prompt = "Add"
        panel.message = "Choose an app whose Live Activity Disbar should hide."
        guard panel.runModal() == .OK, let url = panel.url,
              let bundleID = Bundle(url: url)?.bundleIdentifier else { return }
        ProtectionOverrideManager.addInBackground(clientID: bundleID) { [weak self] in
            self?.clients = $0
            self?.removedClients = ProtectionOverrideManager.removedClients
        }
    }

    /// The minus button: take an app off the list and show its Live Activity again.
    func remove(_ client: DetectedClient) {
        ProtectionOverrideManager.removeInBackground(clientID: client.id) { [weak self] in
            self?.clients = $0
            self?.removedClients = ProtectionOverrideManager.removedClients
        }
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
        ProtectionOverrideManager.loadDetectedClients { [weak self] in self?.clients = $0 }
        mode = ProtectionOverrideManager.mode
        showsMenuBarIcon = !MenuBarHidingManager.shared.hidesMenuBarIcon
        openAtLogin = LoginItemManager.isEnabled
        loginNeedsApproval = LoginItemManager.needsApproval
        protectionOverrideAllowed = AXIsProcessTrusted()
        menuBarError = MenuBarHidingManager.shared.statusError
        isUnsupported = ControlCenterMenuBarHider.shared.isUnsupported
        removedClients = ProtectionOverrideManager.removedClients
        showsIconForNewApps = MenuBarHidingManager.shared.showsIconForNewApps
        Task { await refreshAccess() }
    }

    private func refreshAccess(maxAge: TimeInterval? = nil) async {
        // The Preferences check writes a throwaway key, so repeat it often only while access is missing.
        let maxAge = maxAge ?? (preferencesAccess ? 30 : 3)
        let (controlCenter, preferences) = await Task.detached(priority: .utility) {
            (FileAccess.controlCenterReadable(), FileAccess.preferencesWritable(maxAge: maxAge))
        }.value
        let gained = (controlCenter && !controlCenterAccess) || (preferences && !preferencesAccess)
        controlCenterAccess = controlCenter
        preferencesAccess = preferences
        // Access was just granted: apply right away, no Quit & Reopen needed.
        if gained { MenuBarHidingManager.shared.startIfActive() }
        if gained && controlCenter && preferences {
            NotificationCenter.default.post(name: .disbarAccessGranted, object: nil)
        }
    }

    /// Polls while the window is open, so granting access shows up right away.
    func monitor() async {
        refresh()
        var tick = 0
        while (try? await Task.sleep(for: .seconds(1))) != nil {
            tick += 1
            protectionOverrideAllowed = AXIsProcessTrusted()
            menuBarError = MenuBarHidingManager.shared.statusError
            isUnsupported = ControlCenterMenuBarHider.shared.isUnsupported
            if tick.isMultiple(of: 3) { refresh() }
        }
    }
}
