import AppKit
import ApplicationServices
import SwiftUI

/// Starts and stops Disbar's background work: hiding the fallback menu bar icon, and watching for
/// apps that start a Protection Override Live Activity.
@MainActor
final class MenuBarHidingManager {
    static let shared = MenuBarHidingManager()

    private static let enabledKey = "coverMenuBarIconEnabled"
    private static let setupCompleteKey = "onboardingCompletedV1"
    private static let newAppsKey = "showMenuBarIconForNewApps"
    private static let approvedKey = "approvedMenuBarIconClients"

    /// An app the user hasn't approved is using Protection Override, so the icon is shown for now.
    private var newAppInControl = false
    private var newAppTimer: Timer?

    private init() {}

    /// Disbar hides the fallback menu bar icon. In the window this is the inverse: the "Menu bar icon"
    /// switch means "shown in the menu bar", like System Settings › Menu Bar.
    var hidesMenuBarIcon: Bool {
        get { UserDefaults.standard.bool(forKey: Self.enabledKey) }
        set {
            UserDefaults.standard.set(newValue, forKey: Self.enabledKey)
            applyIcon()
        }
    }

    private func applyIcon() {
        let hider = ControlCenterMenuBarHider.shared
        let hide = hidesMenuBarIcon && !newAppInControl
        hider.hidesIcon = hide
        if hide {
            hider.expectIcon()
            start()
        } else {
            // Restoring stops the watchers; restart them if Live Activities still need hiding.
            hider.disableAndRestore { [weak self] in self?.startIfActive() }
        }
        updateNewAppTimer()
    }

    // MARK: - New apps

    /// While the icon is hidden, show it again whenever an app the user hasn't approved uses
    /// Protection Override, so a new app taking control doesn't go unnoticed.
    var showsIconForNewApps: Bool {
        get { UserDefaults.standard.bool(forKey: Self.newAppsKey) }
        set {
            guard newValue != showsIconForNewApps else { return }
            // Apps that already use Protection Override count as approved.
            if newValue { approvedClients = Set(ProtectionOverrideManager.detectedClients().map(\.id)) }
            UserDefaults.standard.set(newValue, forKey: Self.newAppsKey)
            if !newValue && newAppInControl {
                newAppInControl = false
                applyIcon()
            } else {
                updateNewAppTimer()
            }
        }
    }

    var approvedClients: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: Self.approvedKey) ?? []) }
        set { UserDefaults.standard.set(newValue.sorted(), forKey: Self.approvedKey) }
    }

    /// The apps currently bringing the icon back.
    func newApps(in clients: [DetectedClient]) -> [DetectedClient] {
        guard showsIconForNewApps else { return [] }
        return ProtectionOverrideManager.unapproved(clients, approved: approvedClients)
    }

    func approve(_ id: String) {
        approvedClients.insert(id)
        checkForNewApps()
    }

    private func updateNewAppTimer() {
        guard hasCompletedOnboarding && hidesMenuBarIcon && showsIconForNewApps else {
            newAppTimer?.invalidate()
            newAppTimer = nil
            newAppInControl = false
            return
        }
        guard newAppTimer == nil else { return }
        newAppTimer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { _ in
            Task { @MainActor in MenuBarHidingManager.shared.checkForNewApps() }
        }
        checkForNewApps()
    }

    private func checkForNewApps() {
        ProtectionOverrideManager.loadDetectedClients { [weak self] clients in
            guard let self, self.newAppTimer != nil else { return }
            let inControl = !self.newApps(in: clients).isEmpty
            guard inControl != self.newAppInControl else { return }
            self.newAppInControl = inControl
            self.applyIcon()
        }
    }

    /// Disbar has something to keep hidden, so it keeps running after its window closes.
    /// Nothing runs before setup is done, so a fresh install doesn't start hiding before the user
    /// has chosen what to hide.
    var isActive: Bool {
        hasCompletedOnboarding && (hidesMenuBarIcon || ProtectionOverrideManager.mode.hides)
    }

    var hasCompletedOnboarding: Bool {
        get {
            if UserDefaults.standard.bool(forKey: Self.setupCompleteKey) {
                return true
            }
            // Existing users who already enabled hiding and granted access skip setup automatically.
            return hidesMenuBarIcon && FileAccess.controlCenterReadable()
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Self.setupCompleteKey)
        }
    }

    var statusError: String? {
        ControlCenterMenuBarHider.shared.statusError
    }

    /// The user just hid a Live Activity, so macOS is about to show the menu bar icon in its place.
    func startExpectingIcon() {
        ControlCenterMenuBarHider.shared.expectIcon()
        startIfActive()
    }

    func startIfActive(forceReapply: Bool = false) {
        ControlCenterMenuBarHider.shared.hidesIcon = hidesMenuBarIcon && !newAppInControl
        updateNewAppTimer()
        guard isActive else {
            ControlCenterMenuBarHider.shared.stopWatchers()
            return
        }
        start(forceRestart: forceReapply)
    }

    func handleApplicationWillTerminate() {
        // Keep Control Center preference intact across quits/reboots; only stop watchers.
        ControlCenterMenuBarHider.shared.stopWatchers()
    }

    private func start(forceRestart: Bool = false) {
        ProtectionOverrideManager.applyInBackground()
        ControlCenterMenuBarHider.shared.start(forceRestart: forceRestart)
        // Already running (for Live Activities): apply the icon change now.
        ControlCenterMenuBarHider.shared.ensureHidden()
    }
}
