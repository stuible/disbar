import AppKit
import ApplicationServices
import SwiftUI

@MainActor
enum SystemSettingsLinks {
    /// Opens Privacy & Security, the closest link to Full Disk Access on macOS 27.3. Also starts the
    /// helper that reopens Disbar if macOS quits it to apply the permission.
    static func openFullDiskAccess() {
        AccessRelauncher.arm()
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles") {
            NSWorkspace.shared.open(url)
        }
    }

    static func openProtectionOverride() {
        let opts = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(opts)
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }
}
