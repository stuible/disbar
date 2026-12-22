import SwiftUI

/// "General": open at login, and whether Disbar has the access it needs.
struct GeneralSection: View {
    let model: AppModel

    var body: some View {
        Section(L10n.tr("General")) {
            Toggle(isOn: Binding(get: { model.openAtLogin }, set: model.setOpenAtLogin)) {
                FormRowLabel(title: L10n.tr("Open at login"),
                             subtitle: model.loginNeedsApproval ? L10n.tr("Allow Disbar in Login Items.") : nil) {
                    IconTile("power", color: .gray)
                }
            }
            Picker(selection: Binding(get: { model.language }, set: model.setLanguage)) {
                ForEach(AppLanguage.allCases) { Text($0.displayName).tag($0) }
            } label: {
                FormRowLabel(title: L10n.tr("Language")) { IconTile("globe", color: .blue) }
            }
            .pickerStyle(.menu)
            LabeledContent {
                FileAccessStatus(access: model.access)
            } label: {
                FormRowLabel(title: L10n.tr("Settings file access")) { IconTile("doc.badge.gearshape.fill", color: .gray) }
            }
            LabeledContent {
                StatusDetail.allowed(model.protectionOverrideAllowed)
            } label: {
                FormRowLabel(title: L10n.tr("Protection Override")) { IconTile("hand.raised.fill", color: .blue) }
            }
        }
    }
}
