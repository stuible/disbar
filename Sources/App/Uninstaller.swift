import AppKit

@MainActor
enum Uninstaller {
    static func restore() async -> Bool {
        let menuOK = await withCheckedContinuation { continuation in
            ControlCenterMenuBarHider.shared.restorePreferences { continuation.resume(returning: $0) }
        }
        let activitiesOK = await ProtectionOverrideManager.restore()
        return menuOK && activitiesOK
    }

    static func confirmAndUninstall() {
        let alert = NSAlert()
        alert.messageText = L10n.tr("Uninstall Disbar?")
        alert.informativeText = L10n.tr("Disbar will put the Protection Override menu bar icon and Live Activities back the way macOS had them, remove itself from Login Items, and move itself to the Trash.\n\nYou can also remove Disbar’s file access and System & App Protection Override in System Settings › Privacy & Security afterwards.")
        alert.addButton(withTitle: L10n.tr("Uninstall"))
        alert.addButton(withTitle: L10n.tr("Cancel"))
        alert.buttons.first?.hasDestructiveAction = true
        guard alert.runModal() == .alertFirstButtonReturn else { return }

        Task {
            AccessRelauncher.disarm()
            (NSApp.delegate as? AppDelegate)?.discardSettingsWindow()
            NSApp.windows.forEach { $0.orderOut(nil) }
            guard await restore() else {
                let error = NSAlert()
                error.messageText = L10n.tr("Could not restore all settings")
                error.informativeText = L10n.tr("Check Disbar’s access to its settings files, then reopen Disbar and try uninstalling again. Your saved settings have been kept.")
                error.runModal()
                NSApp.terminate(nil)
                return
            }
            LoginItemManager.setEnabled(false)
            if let bid = Bundle.main.bundleIdentifier {
                UserDefaults.standard.removePersistentDomain(forName: bid)
            }
            do {
                try FileManager.default.trashItem(at: Bundle.main.bundleURL, resultingItemURL: nil)
            } catch {
                let fail = NSAlert()
                fail.messageText = L10n.tr("Settings were restored, but Disbar couldn’t be moved to the Trash")
                fail.informativeText = L10n.tr("Drag Disbar to the Trash in Finder to finish uninstalling.\n\n%@", error.localizedDescription)
                fail.runModal()
                NSWorkspace.shared.activateFileViewerSelecting([Bundle.main.bundleURL])
            }
            NSApp.terminate(nil)
        }
    }
}
