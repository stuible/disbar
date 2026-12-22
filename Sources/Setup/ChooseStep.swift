import SwiftUI

/// Setup step 3: what appears while an app uses Protection Override. Applied when Done is clicked.
struct ChooseStep: View {
    @Bindable var model: AppModel
    let onBack: () -> Void
    let onDone: () -> Void

    @State private var indicator = Indicator.none
    @State private var audience = IndicatorAudience.untrustedApps
    @State private var openAtLogin = true

    var body: some View {
        VStack(spacing: 0) {
            SetupHeader(title: L10n.tr("Choose What You See"), subtitle: L10n.tr("You can change this any time from the Disbar window."))
                .padding(.horizontal, 24)
            Form {
                Section {
                    IndicatorPicker(selection: indicator) { indicator = $0 }
                    if indicator != .none {
                        Picker(selection: $audience) {
                            ForEach(IndicatorAudience.allCases) { Text($0.title).tag($0) }
                        } label: {
                            FormRowLabel(title: L10n.tr("Show it for"), subtitle: audienceSubtitle)
                        }
                        .pickerStyle(.menu)
                    }
                } header: {
                    Text(L10n.tr("Protection Override Indicator"))
                } footer: {
                    Text(footer)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Section {
                    Toggle(isOn: $openAtLogin) {
                        FormRowLabel(title: L10n.tr("Open at login"), subtitle: L10n.tr("Keeps your choice in place after you restart.")) {
                            IconTile("power", color: .gray)
                        }
                    }
                }
            }
            .formStyle(.grouped)
            .scrollDisabled(true)
            .fitToContent()
            SetupFooter(step: .choose, primary: L10n.tr("Done"), onBack: onBack) {
                model.setOpenAtLogin(openAtLogin)
                // Saved before onboarding completes (which starts background work), so nothing runs
                // with the defaults first.
                model.apply(indicator, audience)
                MenuBarHidingManager.shared.hasCompletedOnboarding = true
                onDone()
            }
            .padding(.horizontal, 24)
        }
        .padding(.top, 8)
        .padding(.bottom, 20)
    }

    private var audienceSubtitle: String? {
        audience == .untrustedApps ? L10n.tr("Apps you trust stay quiet.") : nil
    }

    private var footer: String {
        switch (indicator, audience) {
        case (.none, _):
            L10n.tr("Nothing appears when an app uses Protection Override. Recommended.")
        case (_, .untrustedApps):
            L10n.tr("Apps show up in the Disbar window once they use Protection Override. Turn them on there to trust them.")
        case (.menuBarIcon, .allApps):
            L10n.tr("Live Activities stay hidden, and the menu bar icon appears for every app.")
        case (.liveActivity, .allApps):
            L10n.tr("Disbar leaves the Live Activity as macOS shows it.")
        }
    }
}
