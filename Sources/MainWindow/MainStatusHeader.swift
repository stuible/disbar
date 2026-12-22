import SwiftUI

/// The main window's status header: what Disbar is doing, chosen from the model's state.
/// Titles say only whether Disbar is enabled or disabled; the message carries the details.
struct MainStatusHeader: View {
    let model: AppModel

    var body: StatusHeader {
        let warning = "exclamationmark.triangle.fill"
        if model.isUnsupported {
            let version = ProcessInfo.processInfo.operatingSystemVersion
            return StatusHeader(
                title: L10n.tr("macOS %d.%d isn't supported yet", version.majorVersion, version.minorVersion),
                message: L10n.tr("Disbar can't hide the menu bar icon here. An update is on the way."),
                symbol: warning, color: .orange,
                action: .init(title: L10n.tr("Check for Updates…")) { UpdaterManager.shared.checkForUpdates() })
        }
        let allowAccess = StatusHeader.Action(title: L10n.tr("Allow Access…"), prominent: true) {
            model.allowAccess()
        }
        switch model.access {
        case .none:
            return StatusHeader(title: L10n.tr("Disbar needs attention"),
                                message: L10n.tr("Disbar lost access to its settings files, so the icon may come back."),
                                symbol: warning, color: .orange, action: allowAccess)
        case .partial where !model.preferencesAccess && model.hidesLiveActivity:
            return StatusHeader(title: L10n.tr("The Live Activity can't be hidden"),
                                message: L10n.tr("Allow access to the Live Activity settings so Disbar can save this."),
                                symbol: warning, color: .orange, action: allowAccess)
        case .partial where !model.controlCenterAccess && !model.showsMenuBarIcon:
            return StatusHeader(title: L10n.tr("The menu bar icon can't be hidden"),
                                message: L10n.tr("Allow access to the menu bar settings so Disbar can change it."),
                                symbol: warning, color: .orange, action: allowAccess)
        case .partial:
            // The indicator picker needs both files, so it stays disabled until both are allowed.
            return StatusHeader(title: L10n.tr("Disbar needs access"),
                                message: L10n.tr("Allow access to both settings files to change what you see."),
                                symbol: warning, color: .orange, action: allowAccess)
        default:
            break
        }
        if let error = model.menuBarError {
            // Hiding or restoring the icon failed: try the same change again.
            return StatusHeader(title: L10n.tr("Disbar needs attention"), message: error, symbol: warning, color: .orange,
                                action: .init(title: L10n.tr("Try Again")) {
                                    model.retryMenuBarAction()
                                })
        }
        if model.isApplyingChange {
            return StatusHeader(title: model.wantsAnyHiding ? L10n.tr("Disbar enabled") : L10n.tr("Disbar disabled"),
                                message: L10n.tr("Applying your change…"),
                                symbol: nil, color: .secondary, inProgress: true)
        }
        switch model.iconCheck {
        case .hiding:
            return StatusHeader(title: L10n.tr("Disbar enabled"),
                                message: model.protectionOverrideAllowed
                                    ? L10n.tr("Hiding the menu bar icon… macOS is showing it right now.")
                                    : L10n.tr("Hiding the menu bar icon in the background…"),
                                symbol: nil, color: .secondary, inProgress: true)
        case .failed where !model.protectionOverrideAllowed:
            // Disbar tried, but macOS never reported the icon going away, and there's no way to look.
            return StatusHeader(title: L10n.tr("Disbar needs attention"),
                                message: L10n.tr("Disbar tried removing the menu bar icon, but macOS never reported it gone. Allow Protection Override so Disbar can check the menu bar directly."),
                                symbol: warning, color: .orange,
                                action: .init(title: L10n.tr("Allow Protection Override…")) {
                                    SystemSettingsLinks.openProtectionOverride()
                                })
        case .failed:
            return StatusHeader(title: L10n.tr("Disbar needs attention"),
                                message: L10n.tr("The menu bar icon is still showing. Disbar couldn't remove it and will keep trying every few minutes."),
                                symbol: warning, color: .orange,
                                action: .init(title: L10n.tr("Try Again")) { model.retryMenuBarAction() })
        case .matches:
            break
        }
        if model.loginNeedsApproval {
            return StatusHeader(title: L10n.tr("Open at login needs approval"),
                                message: L10n.tr("Allow Disbar in Login Items so it keeps working after a restart."),
                                symbol: warning, color: .orange,
                                action: .init(title: L10n.tr("Open Login Items…")) { LoginItemManager.openLoginItemsSettings() })
        }
        guard model.wantsAnyHiding else {
            return StatusHeader(title: L10n.tr("Disbar disabled"), message: L10n.tr("macOS shows the Live Activity for every app."),
                                symbol: "checkmark.circle.fill", color: .green)
        }
        if !model.protectionOverrideAllowed && !model.showsMenuBarIcon && model.untrustedInControl.isEmpty {
            // Without Protection Override Disbar can't read the menu bar, so it can't confirm the icon.
            // It still removes it, using what macOS writes to the log.
            let allow = StatusHeader.Action(title: L10n.tr("Allow Protection Override…")) {
                SystemSettingsLinks.openProtectionOverride()
            }
            return StatusHeader(title: L10n.tr("Disbar enabled"),
                                message: L10n.tr("Disbar hides the menu bar icon automatically, but can't confirm it's gone without Protection Override."),
                                symbol: "questionmark.circle.fill", color: .secondary, action: allow)
        }
        if let app = model.untrustedInControl.first {
            let others = model.untrustedInControl.count - 1
            let message = others == 0
                ? L10n.tr("%@ isn't trusted, so %@ is showing.", app.displayName, model.indicator.noun)
                : L10n.tr("%@ and %d more aren't trusted, so %@ is showing.", app.displayName, others, model.indicator.noun)
            return StatusHeader(title: L10n.tr("Disbar enabled"), message: message,
                                symbol: "info.circle.fill", color: .blue)
        }
        return StatusHeader(title: L10n.tr("Disbar enabled"), message: onMessage, symbol: "checkmark.circle.fill", color: .green)
    }

    private var onMessage: String {
        switch (model.indicator, model.audience) {
        case (.none, _): L10n.tr("Live Activities and the menu bar icon are hidden.")
        case (.menuBarIcon, .allApps): L10n.tr("Live Activities are hidden. Apps show the menu bar icon instead.")
        case (.menuBarIcon, .untrustedApps): L10n.tr("Trusted apps stay quiet. Other apps show the menu bar icon.")
        case (.liveActivity, .untrustedApps): L10n.tr("Trusted apps stay quiet. Other apps show the Live Activity.")
        case (.liveActivity, .allApps): L10n.tr("macOS shows the Live Activity for every app.")
        }
    }
}
