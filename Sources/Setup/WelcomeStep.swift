import SwiftUI

/// Setup step 1: what Disbar does, in three lines.
struct WelcomeStep: View {
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 22) {
            SetupHeader(title: L10n.tr("Welcome to Disbar"),
                        subtitle: L10n.tr("macOS shows a Live Activity and a menu bar icon whenever an app uses System & App Protection Override. Disbar keeps them out of your way."),
                        iconSize: 88)
            VStack(alignment: .leading, spacing: 16) {
                WelcomeFeature(title: L10n.tr("Choose what you see"),
                        subtitle: L10n.tr("Nothing, the menu bar icon, or the Live Activity when an app takes control.")) {
                    // eye.slash is wider than the other two at the same size, so it's drawn smaller.
                    Image(systemName: "eye.slash.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(.blue)
                }
                WelcomeFeature(title: L10n.tr("Trust the apps you use"),
                        subtitle: L10n.tr("Only apps you haven't trusted show an indicator. Your choice stays after restarts.")) {
                    MenuBarGlyph()
                        .frame(width: 26, height: 26)
                        .foregroundStyle(.indigo)
                }
                WelcomeFeature(title: L10n.tr("Keep your Mac protected"),
                        subtitle: L10n.tr("Nothing is disabled. Turn Disbar off and everything comes back.")) {
                    Image(systemName: "checkmark.shield.fill")
                        .font(.system(size: 26))
                        .foregroundStyle(.white, .green)
                }
            }
            .padding(.horizontal, 12)
            SetupFooter(step: .welcome, onPrimary: onContinue)
        }
        .padding(EdgeInsets(top: 8, leading: 32, bottom: 22, trailing: 32))
    }
}
