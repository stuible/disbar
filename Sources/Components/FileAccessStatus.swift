import SwiftUI

/// Whether Disbar can reach its settings files: Allowed, Incomplete (one of two), or not.
struct FileAccessStatus: View {
    let access: AppModel.Access

    var body: some View {
        switch access {
        case .full: StatusDetail.allowed(true)
        case .partial: StatusDetail.allowed(false, otherwise: L10n.tr("Incomplete"))
        case .none: StatusDetail.allowed(false)
        }
    }
}
