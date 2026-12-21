import AppKit
import SwiftUI

/// The Disbar window after setup: a status header, the Protection Override Indicator picker,
/// General, and (for Untrusted Apps) the Trusted Apps list.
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

            indicatorSection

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

            if model.showsTrustedApps {
                SelectedAppsSection(model: model)
            }
        }
        .formStyle(.grouped)
        .fitToContent(maxHeight: 670)
    }

    private var footer: some View {
        HStack {
            Text(model.wantsAnyHiding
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
        case .none:
            return StatusHeader(title: "Disbar needs attention",
                                message: "Disbar lost access to its settings files, so the icon may come back.",
                                symbol: warning, color: .orange, action: allowAccess)
        case .partial where !model.preferencesAccess && model.hidesLiveActivity:
            return StatusHeader(title: "The Live Activity can't be hidden",
                                message: "Allow access to the Live Activity settings so Disbar can save this.",
                                symbol: warning, color: .orange, action: allowAccess)
        case .partial where !model.controlCenterAccess && !model.showsMenuBarIcon:
            return StatusHeader(title: "The menu bar icon can't be hidden",
                                message: "Allow access to the menu bar settings so Disbar can change it.",
                                symbol: warning, color: .orange, action: allowAccess)
        case .partial:
            // The indicator picker needs both files, so it stays disabled until both are allowed.
            return StatusHeader(title: "Disbar needs access",
                                message: "Allow access to both settings files to change what you see.",
                                symbol: warning, color: .orange, action: allowAccess)
        default:
            break
        }
        if let error = model.menuBarError {
            // Hiding or restoring the icon failed: try the same change again.
            return StatusHeader(title: "Disbar needs attention", message: error, symbol: warning, color: .orange,
                                action: .init(title: "Try Again") {
                                    model.retryMenuBarAction()
                                })
        }
        if model.isApplyingChange {
            return StatusHeader(title: "Applying your change…", message: onMessage,
                                symbol: nil, color: .secondary, inProgress: true)
        }
        switch model.iconCheck {
        case .hiding:
            return StatusHeader(title: "Hiding the menu bar icon…",
                                message: "macOS is showing it right now. Disbar is removing it.",
                                symbol: nil, color: .secondary, inProgress: true)
        case .failed:
            return StatusHeader(title: "The menu bar icon is still showing",
                                message: "Disbar couldn't remove it and will keep trying every few minutes.",
                                symbol: "xmark.circle.fill", color: .red,
                                action: .init(title: "Try Again") { model.retryMenuBarAction() })
        case .matches:
            break
        }
        if model.loginNeedsApproval {
            return StatusHeader(title: "Open at login needs approval",
                                message: "Allow Disbar in Login Items so it keeps working after a restart.",
                                symbol: warning, color: .orange,
                                action: .init(title: "Open Login Items…") { LoginItemManager.openLoginItemsSettings() })
        }
        guard model.wantsAnyHiding else {
            return StatusHeader(title: "Disbar is off", message: "macOS shows the Live Activity for every app.",
                                symbol: "checkmark.circle.fill", color: .green)
        }
        if !model.protectionOverrideAllowed && !model.showsMenuBarIcon {
            // Without Protection Override Disbar can't read the menu bar, so it can't confirm the icon.
            let allow = StatusHeader.Action(title: "Allow Protection Override…") {
                SystemSettingsLinks.openProtectionOverride()
            }
            if model.iconForUntrustedApps {
                return StatusHeader(title: "Disbar can't tell apps apart",
                                    message: "Without Protection Override, Disbar can't see which app is in control, so the menu bar icon stays shown for every app.",
                                    symbol: "questionmark.circle.fill", color: .secondary, action: allow)
            }
            return StatusHeader(title: "Disbar can't check the menu bar",
                                message: "Without Protection Override, Disbar can't see whether the menu bar icon is hidden.",
                                symbol: "questionmark.circle.fill", color: .secondary, action: allow)
        }
        if let app = model.untrustedInControl.first {
            let others = model.untrustedInControl.count - 1
            let who = others == 0 ? "\(app.displayName) isn't" : "\(app.displayName) and \(others) more aren't"
            return StatusHeader(title: "Disbar is on", message: "\(who) trusted, so \(model.indicator.noun) is showing.",
                                symbol: "info.circle.fill", color: .blue)
        }
        return StatusHeader(title: "Disbar is on", message: onMessage, symbol: "checkmark.circle.fill", color: .green)
    }

    private var onMessage: String {
        switch (model.indicator, model.audience) {
        case (.none, _): "Live Activities and the menu bar icon are hidden."
        case (.menuBarIcon, .allApps): "Live Activities are hidden. Apps show the menu bar icon instead."
        case (.menuBarIcon, .untrustedApps): "Trusted apps stay quiet. Other apps show the menu bar icon."
        case (.liveActivity, .untrustedApps): "Trusted apps stay quiet. Other apps show the Live Activity."
        case (.liveActivity, .allApps): "macOS shows the Live Activity for every app."
        }
    }

    // MARK: - Indicator

    private var indicatorSection: some View {
        Section {
            IndicatorPicker(selection: model.indicator, onSelect: model.setIndicator)
            if model.indicator != .none {
                Picker(selection: Binding(get: { model.audience }, set: model.setAudience)) {
                    ForEach(IndicatorAudience.allCases) { Text($0.title).tag($0) }
                } label: {
                    FormRowLabel(title: "Show it for", subtitle: audienceSubtitle)
                }
                .pickerStyle(.menu)
            }
        } header: {
            Text("Protection Override Indicator")
        } footer: {
            Text(indicatorFooter)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        // Without access to both settings files (or the private API), choices couldn't be applied.
        .disabled(!model.preferencesAccess || !model.controlCenterAccess || model.isUnsupported
                  || !ProtectionOverrideManager.isPrivateAPIAvailable)
    }

    private var audienceSubtitle: String? {
        guard model.audience == .untrustedApps else { return nil }
        if model.indicator == .menuBarIcon && !model.protectionOverrideAllowed {
            // Without it Disbar can't check the menu bar without restarting it, so the icon stays shown.
            return "Allow Protection Override in General so Disbar can tell apps apart."
        }
        return "Trusted apps, listed below, never show it."
    }

    private var indicatorFooter: String {
        if !ProtectionOverrideManager.isPrivateAPIAvailable { return "Not supported on this version of macOS." }
        if model.isUnsupported {
            let version = ProcessInfo.processInfo.operatingSystemVersion
            return "Disbar can't hide the menu bar icon on macOS \(version.majorVersion).\(version.minorVersion) yet."
        }
        if !model.preferencesAccess || !model.controlCenterAccess { return "Allow access to Disbar's settings files to change this." }
        return "The menu bar icon is what macOS shows when a Live Activity is hidden."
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
