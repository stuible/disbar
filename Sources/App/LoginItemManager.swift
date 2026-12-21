import AppKit
import ServiceManagement

@MainActor
enum LoginItemManager {
    /// The pre-1.3 hand-written LaunchAgent, migrated away from on launch.
    private static var legacyPlistURL: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/LaunchAgents/com.stuible.Disbar.plist")
    }

    static var status: SMAppService.Status { SMAppService.mainApp.status }

    static var isEnabled: Bool { status == .enabled }
    static var needsApproval: Bool { status == .requiresApproval }

    static func setEnabled(_ enabled: Bool) {
        do {
            if enabled {
                if status != .enabled { try SMAppService.mainApp.register() }
            } else {
                if status != .notRegistered && status != .notFound { try SMAppService.mainApp.unregister() }
            }
        } catch {
            NSLog("Disbar: login item update failed: \(error)")
        }
    }

    /// Replaces the old LaunchAgent with a proper Login Item, keeping the user's choice.
    static func migrateLegacyLaunchAgent() {
        guard FileManager.default.fileExists(atPath: legacyPlistURL.path) else { return }
        try? FileManager.default.removeItem(at: legacyPlistURL)
        setEnabled(true)
    }

    static func openLoginItemsSettings() {
        SMAppService.openSystemSettingsLoginItems()
    }

    /// True when macOS launched us as a login item (so we stay invisible).
    static var wasLaunchedAtLogin: Bool {
        guard let event = NSAppleEventManager.shared().currentAppleEvent else { return false }
        return event.eventID == AEEventID(kAEOpenApplication)
            && event.paramDescriptor(forKeyword: AEKeyword(keyAEPropData))?.enumCodeValue == OSType(keyAELaunchedAsLogInItem)
    }
}
