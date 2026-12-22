import SwiftUI

/// The trailing control of a settings-file row in setup: Allowed once granted, otherwise Allow….
struct AccessAllowControl: View {
    let granted: Bool
    let allow: () -> Void

    var body: some View {
        if granted {
            StatusDetail.allowed(true)
        } else {
            Button(L10n.tr("Allow…"), action: allow)
        }
    }
}
