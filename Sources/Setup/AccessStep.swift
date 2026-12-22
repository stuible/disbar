import SwiftUI

/// Setup step 2: access to two settings files (required, chosen in Open panels) and Protection Override (recommended), with live status.
struct AccessStep: View {
    @Bindable var model: AppModel
    var permissionsOnly = false
    let onBack: () -> Void
    let onContinue: () -> Void
    @State private var showsFullDiskAccess = false

    var body: some View {
        VStack(spacing: 0) {
            SetupHeader(title: L10n.tr("Allow Access"),
                        subtitle: L10n.tr("Disbar hides the Live Activity and menu bar icon by changing two macOS settings files. Click Allow… next to each, then click Allow in the window that opens. Disbar picks the right file for you."))
                .padding(.horizontal, 24)
            Form {
                Section {
                    LabeledContent {
                        AccessAllowControl(granted: model.controlCenterAccess) { model.allowAccess([.controlCenter]) }
                    } label: {
                        FormRowLabel(title: L10n.tr("Menu bar settings"),
                                     subtitle: L10n.tr("Control Center’s “Preferences” folder, which lists the menu bar icons. Disbar marks the icon as hidden there.")) {
                            IconTile(.menuBarGlyph, color: .indigo)
                        }
                    }
                    LabeledContent {
                        AccessAllowControl(granted: model.preferencesAccess) { model.allowAccess([.universalAccess]) }
                    } label: {
                        FormRowLabel(title: L10n.tr("Live Activity settings"),
                                     subtitle: L10n.tr("com.apple.universalaccess.plist, macOS’s list of apps with a hidden Live Activity. Disbar adds apps to it.")) {
                            IconTile("eye.slash.fill", color: .blue)
                        }
                    }
                    LabeledContent {
                        if model.protectionOverrideAllowed {
                            StatusDetail.allowed(true)
                        } else {
                            Button(L10n.tr("Open Settings…")) { SystemSettingsLinks.openProtectionOverride() }
                        }
                    } label: {
                        FormRowLabel(title: L10n.tr("System & App Protection Override"),
                                     subtitle: L10n.tr("Recommended. Lets Disbar confirm the menu bar icon is gone.")) {
                            IconTile("hand.raised.fill", color: .blue)
                        }
                    }
                    if !model.protectionOverrideAllowed {
                        NumberedSteps([
                            L10n.tr("Click **Open Settings…**"),
                            L10n.tr("Click **+** below the list, choose **Disbar**, then click **Add**."),
                            L10n.tr("Click **OK** next to each item, then **Allow System & App Protection Override**."),
                            L10n.tr("Enter your password if asked."),
                        ])
                    }
                } footer: {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(L10n.tr("Disbar changes nothing else in these files or anywhere else, and nothing leaves your Mac. You can remove access in System Settings › Privacy & Security."))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        if model.access != .full {
                            DisclosureGroup(isExpanded: $showsFullDiskAccess) {
                                VStack(alignment: .leading, spacing: 8) {
                                    NumberedSteps([
                                        L10n.tr("Click **Open Full Disk Access Settings…** below, then **Full Disk Access**."),
                                        L10n.tr("Click **+**, choose **Disbar**, then click **Add**."),
                                        L10n.tr("Click **Bypass System Protections**, then **OK** next to each item and **Turn On Full Disk Access**."),
                                        L10n.tr("Enter your password and click **Modify Settings**."),
                                    ])
                                    Button(L10n.tr("Open Full Disk Access Settings…")) { SystemSettingsLinks.openFullDiskAccess() }
                                }
                                .padding(.top, 2)
                            } label: {
                                // On macOS only the triangle toggles a DisclosureGroup; make the label toggle it too.
                                Button(L10n.tr("Can’t select a file? Use Full Disk Access instead")) {
                                    withAnimation { showsFullDiskAccess.toggle() }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .font(.subheadline)
                }
            }
            .formStyle(.grouped)
            .scrollDisabled(true)
            .fitToContent()
            SetupFooter(step: permissionsOnly ? nil : .access,
                        waiting: model.hasAnyAccess ? nil : L10n.tr("Waiting for access…"),
                        primary: permissionsOnly ? L10n.tr("Done") : L10n.tr("Continue"),
                        // From the Permissions… menu item, Done always goes back to the main window.
                        primaryEnabled: permissionsOnly || model.hasAnyAccess,
                        onBack: permissionsOnly ? nil : onBack,
                        onPrimary: onContinue)
                .padding(.horizontal, 24)
        }
        .padding(.top, 8)
        .padding(.bottom, 20)
    }
}
