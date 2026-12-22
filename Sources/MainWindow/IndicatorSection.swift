import SwiftUI

/// "Protection Override Indicator": the picture picker, who sees the indicator, and a footer
/// explaining why the section is disabled when it is.
struct IndicatorSection: View {
    let model: AppModel

    var body: some View {
        Section {
            // Animated where the change happens, so the Form slides rows in and out its own way.
            IndicatorPicker(selection: model.indicator) { indicator in
                withAnimation { model.setIndicator(indicator) }
            }
            if model.indicator != .none {
                Picker(selection: Binding(get: { model.audience }, set: { audience in
                    withAnimation { model.setAudience(audience) }
                })) {
                    ForEach(IndicatorAudience.allCases) { Text($0.title).tag($0) }
                } label: {
                    FormRowLabel(title: L10n.tr("Show it for"), subtitle: audienceSubtitle)
                }
                .pickerStyle(.menu)
            }
        } header: {
            Text(L10n.tr("Protection Override Indicator"))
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
        return L10n.tr("Trusted apps, listed below, never show it.")
    }

    private var indicatorFooter: String {
        if !ProtectionOverrideManager.isPrivateAPIAvailable { return L10n.tr("Not supported on this version of macOS.") }
        if model.isUnsupported {
            let version = ProcessInfo.processInfo.operatingSystemVersion
            return L10n.tr("Disbar can't hide the menu bar icon on macOS %d.%d yet.", version.majorVersion, version.minorVersion)
        }
        if !model.preferencesAccess || !model.controlCenterAccess { return L10n.tr("Allow access to Disbar's settings files to change this.") }
        return L10n.tr("The menu bar icon is what macOS shows when a Live Activity is hidden.")
    }
}
