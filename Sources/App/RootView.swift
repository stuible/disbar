import SwiftUI

struct RootView: View {
    @State private var model = AppModel()
    // Reopened after macOS quit Disbar while it waited for Full Disk Access: go back to that step.
    @State private var showingSetup = !MenuBarHidingManager.shared.hasCompletedOnboarding || AccessRelauncher.isResuming
    @State private var permissionsOnly = MenuBarHidingManager.shared.hasCompletedOnboarding && AccessRelauncher.isResuming

    var body: some View {
        Group {
            if showingSetup {
                SetupView(model: model, permissionsOnly: permissionsOnly) {
                    model.completeOnboarding()
                    showingSetup = false
                }
            } else {
                MainView(model: model)
            }
        }
        .id(model.language)
        .environment(\.locale, model.language.locale)
        .onReceive(NotificationCenter.default.publisher(for: .disbarShowSettings)) { _ in
            // Leave setup only once Disbar has access to at least one folder.
            if MenuBarHidingManager.shared.hasCompletedOnboarding || model.hasAnyAccess {
                model.completeOnboarding()
                showingSetup = false
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .disbarWindowWillClose)) { _ in
            model.resetListOrder()
        }
        .onReceive(NotificationCenter.default.publisher(for: .disbarShowPermissions)) { _ in
            permissionsOnly = MenuBarHidingManager.shared.hasCompletedOnboarding
            showingSetup = true
        }
    }
}
