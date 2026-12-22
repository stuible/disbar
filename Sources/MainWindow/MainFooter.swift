import AppKit
import SwiftUI

/// Below the main window's Form: what closing the window does, and a link to help.
struct MainFooter: View {
    let model: AppModel

    var body: some View {
        HStack {
            Text(model.wantsAnyHiding
                 ? L10n.tr("Closing this window keeps Disbar running in the background.")
                 : L10n.tr("Closing this window quits Disbar."))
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
}
