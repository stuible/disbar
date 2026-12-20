import AppKit
import SwiftUI

/// The Disbar window after setup: a status header, the two Protection Override indicators,
/// General, and (for Selected Apps) the app list.
struct MainView: View {
    @Bindable var model: AppModel

    var body: some View {
        VStack(spacing: 0) {
            form
            footer
        }
        .frame(width: 500)
        .task { await model.monitor() }
    }

    private var form: some View {
        Form {
            Section {
                header
            }

            Section("Protection Override Indicators") {
                liveActivityRow
                menuBarIconRow
                if !model.showsMenuBarIcon {
                    newAppsRows
                }
            }

            Section("General") {
                Toggle(isOn: Binding(get: { model.openAtLogin }, set: model.setOpenAtLogin)) {
                    FormRowLabel(title: "Open at login",
                                 subtitle: model.loginNeedsApproval ? "Allow Disbar in Login Items." : nil) {
                        IconTile("power", color: .gray)
                    }
                }
                LabeledContent {
                    fileAccessDetail
                } label: {
                    FormRowLabel(title: "Settings file access") { IconTile("doc.badge.gearshape.fill", color: .gray) }
                }
                LabeledContent {
                    StatusDetail.allowed(model.protectionOverrideAllowed)
                } label: {
                    FormRowLabel(title: "Protection Override") { IconTile("hand.raised.fill", color: .blue) }
                }
            }

            if model.mode == .selectedApps {
                SelectedAppsSection(model: model)
            }
        }
        .formStyle(.grouped)
        .fitToContent(maxHeight: 670)
    }

    private var footer: some View {
        HStack {
            Text(wantsAnyHiding
                 ? "Closing this window keeps Disbar running in the background."
                 : "Closing this window quits Disbar.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
            HelpLink {
                if let url = URL(string: "https://github.com/stuible/disbar#readme") {
                    NSWorkspace.shared.open(url)
                }
            }
        }
        .padding(.horizontal, 30)
        .padding(.top, 8)
        .padding(.bottom, 16)
    }

    // MARK: - Status header

    private var header: StatusHeader {
        let warning = "exclamationmark.triangle.fill"
        if model.isUnsupported {
            let version = ProcessInfo.processInfo.operatingSystemVersion
            return StatusHeader(
                title: "macOS \(version.majorVersion).\(version.minorVersion) isn't supported yet",
                message: "Disbar can't hide the menu bar icon here. An update is on the way.",
                symbol: warning, color: .orange,
                action: .init(title: "Check for Updates…") { UpdaterManager.shared.checkForUpdates() })
        }
        let allowAccess = StatusHeader.Action(title: "Allow Access…", prominent: true) {
            model.allowAccess()
        }
        switch model.access {
        case .none where wantsAnyHiding:
            return StatusHeader(title: "Disbar needs attention",
                                message: "Disbar lost access to its settings files, so the icon may come back.",
                                symbol: warning, color: .orange, action: allowAccess)
        case .partial where !model.preferencesAccess && model.mode.hides:
            return StatusHeader(title: "The Live Activity can't be hidden",
                                message: "Allow access to the Live Activity settings so Disbar can save this.",
                                symbol: warning, color: .orange, action: allowAccess)
        case .partial where !model.controlCenterAccess && !model.showsMenuBarIcon:
            return StatusHeader(title: "The menu bar icon can't be hidden",
                                message: "Allow access to the menu bar settings so Disbar can change it.",
                                symbol: warning, color: .orange, action: allowAccess)
        default:
            break
        }
        if let error = model.menuBarError {
            // Hiding or restoring the icon failed: try the same change again.
            let showsIcon = model.showsMenuBarIcon
            return StatusHeader(title: "Disbar needs attention", message: error, symbol: warning, color: .orange,
                                action: .init(title: "Try Again") {
                                    if showsIcon {
                                        MenuBarHidingManager.shared.hidesMenuBarIcon = false
                                    } else {
                                        ControlCenterMenuBarHider.shared.ensureHidden(forceRestart: true)
                                    }
                                })
        }
        if model.loginNeedsApproval {
            return StatusHeader(title: "Open at login needs approval",
                                message: "Allow Disbar in Login Items so it keeps working after a restart.",
                                symbol: warning, color: .orange,
                                action: .init(title: "Open Login Items…") { LoginItemManager.openLoginItemsSettings() })
        }
        guard wantsAnyHiding else {
            return StatusHeader(title: "Disbar is off", message: "The Live Activity and its menu bar icon are shown.",
                                symbol: "circle.slash", color: .secondary)
        }
        return StatusHeader(title: "Disbar is on", message: onMessage, symbol: "checkmark.circle.fill", color: .green)
    }

    /// Whether Disbar hides anything, so it keeps running after the window closes.
    private var wantsAnyHiding: Bool {
        (model.mode.hides && ProtectionOverrideManager.isPrivateAPIAvailable) || !model.showsMenuBarIcon
    }

    private var onMessage: String {
        let icon = !model.showsMenuBarIcon
        switch model.mode {
        case .allApps:
            return icon ? "Hiding the Live Activity and its menu bar icon." : "Hiding the Live Activity."
        case .selectedApps:
            let total = model.listedClients.count
            let apps = "Hiding the Live Activity for \(model.hiddenCount) of \(total) \(total == 1 ? "app" : "apps")"
            return icon ? apps + ", and its menu bar icon." : apps + "."
        case .shown:
            return "Hiding the menu bar icon."
        }
    }

    // MARK: - Indicators

    private var liveActivityRow: some View {
        Picker(selection: Binding(get: { model.mode }, set: model.setMode)) {
            Text(LiveActivityMode.allApps.title).tag(LiveActivityMode.allApps)
            Text(LiveActivityMode.selectedApps.title).tag(LiveActivityMode.selectedApps)
            Divider()
            Text(LiveActivityMode.shown.title).tag(LiveActivityMode.shown)
        } label: {
            FormRowLabel(title: "Live Activity", subtitle: liveActivitySubtitle) {
                IconTile("eye.slash.fill", color: .blue)
            }
        }
        .pickerStyle(.menu)
        .disabled(!model.preferencesAccess || !ProtectionOverrideManager.isPrivateAPIAvailable)
    }

    private var liveActivitySubtitle: String {
        // Same check main's settings window made: without the private API Disbar doesn't apply modes.
        if !ProtectionOverrideManager.isPrivateAPIAvailable { return "Not supported on this version of macOS." }
        if !model.preferencesAccess { return "Needs access to its settings file." }
        switch model.mode {
        case .allApps:
            let count = model.listedClients.count
            return count == 0 ? "Every app that uses it, including new ones."
                : "All \(count) \(count == 1 ? "app" : "apps") that use it, plus new ones."
        case .selectedApps: return "Choose the apps in the list below."
        case .shown: return "macOS shows it while an app uses Protection Override."
        }
    }

    private var menuBarIconRow: some View {
        Toggle(isOn: Binding(get: { model.showsMenuBarIcon }, set: model.setShowsMenuBarIcon)) {
            FormRowLabel(title: "Menu bar icon", subtitle: menuBarSubtitle) {
                IconTile(.menuBarGlyph, color: .indigo)
            }
        }
        .disabled(model.isUnsupported || !model.controlCenterAccess)
    }

    @ViewBuilder
    private var newAppsRows: some View {
        Toggle(isOn: Binding(get: { model.showsIconForNewApps }, set: model.setShowsIconForNewApps)) {
            FormRowLabel(title: "Show for new apps",
                         subtitle: "Shows the icon while an app you haven't approved uses Protection Override.")
        }
        .disabled(model.isUnsupported || !model.controlCenterAccess)
        ForEach(model.newApps) { client in
            LabeledContent {
                Button("Approve") { model.approve(client) }
            } label: {
                FormRowLabel(title: client.displayName, subtitle: "New app using Protection Override")
            }
        }
    }

    private var menuBarSubtitle: String {
        if model.isUnsupported {
            let version = ProcessInfo.processInfo.operatingSystemVersion
            return "Disbar can't hide it on macOS \(version.majorVersion).\(version.minorVersion) yet."
        }
        if !model.controlCenterAccess { return "Needs access to its settings file." }
        return model.showsMenuBarIcon
            ? "Shown. Turn off to hide it."
            : "Hidden. macOS shows it when the Live Activity is hidden."
    }

    // MARK: - General

    @ViewBuilder
    private var fileAccessDetail: some View {
        switch model.access {
        case .full: StatusDetail.allowed(true)
        case .partial: StatusDetail.allowed(false, otherwise: "Incomplete")
        case .none: StatusDetail.allowed(false)
        }
    }
}
