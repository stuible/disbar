import SwiftUI

/// First run: a three-step setup assistant in the same 500 pt window as the main view.
struct SetupView: View {
    @Bindable var model: AppModel
    /// From the Permissions… menu item: show only the access step, then go back.
    var permissionsOnly = false
    let onDone: () -> Void

    enum Step: Int { case welcome = 1, access, choose }
    /// Reopened after macOS quit Disbar during setup: pick up at Allow Access.
    @State private var step = AccessRelauncher.isResuming ? Step.access : Step.welcome

    var body: some View {
        Group {
            switch step {
            case .welcome:
                WelcomeStep { step = .access }
            case .access:
                AccessStep(model: model, permissionsOnly: permissionsOnly,
                           onBack: {
                               AccessRelauncher.disarm()
                               step = .welcome
                           },
                           onContinue: {
                               AccessRelauncher.disarm()
                               if permissionsOnly { onDone() } else { step = .choose }
                           })
            case .choose:
                ChooseStep(model: model, onBack: { step = .access }, onDone: onDone)
            }
        }
        .frame(width: 500)
        .onAppear { if permissionsOnly { step = .access } }
        .onReceive(NotificationCenter.default.publisher(for: .disbarShowPermissions)) { _ in
            step = .access
        }
        .task { await model.monitor() }
    }
}
