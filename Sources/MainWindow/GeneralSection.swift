import SwiftUI

/// "General": open at login, and whether Disbar has the access it needs.
struct GeneralSection: View {
    let model: AppModel

    var body: some View {
        Section("General") {
            Toggle(isOn: Binding(get: { model.openAtLogin }, set: model.setOpenAtLogin)) {
                FormRowLabel(title: "Open at login",
                             subtitle: model.loginNeedsApproval ? "Allow Disbar in Login Items." : nil) {
                    IconTile("power", color: .gray)
                }
            }
            LabeledContent {
                FileAccessStatus(access: model.access)
            } label: {
                FormRowLabel(title: "Settings file access") { IconTile("doc.badge.gearshape.fill", color: .gray) }
            }
            LabeledContent {
                StatusDetail.allowed(model.protectionOverrideAllowed)
            } label: {
                FormRowLabel(title: "Protection Override") { IconTile("hand.raised.fill", color: .blue) }
            }
        }
    }
}
