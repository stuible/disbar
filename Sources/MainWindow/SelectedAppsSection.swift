import AppKit
import SwiftUI

/// Trusted Apps (issue #15): one switch per app that uses Protection Override, like
/// System Settings › Privacy & Security › Accessibility. It's the window's last section, so the
/// whole Form scrolls instead of a nested list.
struct SelectedAppsSection: View {
    @Bindable var model: AppModel
    @State private var selection: String?
    /// With keyboard navigation on, moving to an app's switch selects its row, so the minus button
    /// works without a mouse.
    @FocusState private var focusedClient: String?

    var body: some View {
        let clients = model.listedClients
        Section {
            Toggle(isOn: $model.hideNewApps) {
                FormRowLabel(title: L10n.tr("Trust new apps automatically"),
                             subtitle: L10n.tr("Off: apps Disbar hasn't seen yet show %@.", model.indicator.noun))
            }
            .withAddRemoveBar(clients.isEmpty ? addRemoveBar : nil)

            ForEach(clients) { client in
                Toggle(isOn: Binding(get: { model.isTrusted(client) },
                                     set: { model.setTrusted($0, for: client) })) {
                    FormRowLabel(title: client.displayName, subtitle: subtitle(for: client)) {
                        Image(nsImage: model.icon(for: client))
                            .resizable()
                            .frame(width: 20, height: 20)
                            .accessibilityHidden(true)
                    }
                }
                .focused($focusedClient, equals: client.id)
                .contentShape(.rect)
                .onTapGesture { selection = client.id }
                .contextMenu {
                    if canRemove { Button(L10n.tr("Remove from List")) { remove(client) } }
                }
                .accessibilityAddTraits(selection == client.id ? .isSelected : [])
                .accessibilityActions {
                    if canRemove { Button(L10n.tr("Remove from List")) { remove(client) } }
                }
                // Grouped Forms ignore listRowBackground on macOS, so the highlight reaches past the
                // row's 10 pt padding itself. It's the unemphasized selection color, so text stays as is.
                .background {
                    if selection == client.id {
                        Color(nsColor: .unemphasizedSelectedContentBackgroundColor)
                            .padding(-10)
                    }
                }
                .withAddRemoveBar(client.id == clients.last?.id ? addRemoveBar : nil)
            }
        } header: {
            Text(L10n.tr("Trusted Apps"))
        } footer: {
            Text(L10n.tr("Turn an app on to trust it. Trusted apps never show an indicator."))
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .onChange(of: focusedClient) { _, id in
            if let id { selection = id }
        }
        // Without access, changes here couldn't be saved (or, for the menu bar icon, applied).
        .disabled(!model.preferencesAccess || (model.indicator == .menuBarIcon && !model.controlCenterAccess))
    }

    private var addRemoveBar: AddRemoveBar {
        AddRemoveBar(onAdd: model.addApp, onRemove: removeSelected,
                     canRemove: canRemove && model.listedClients.contains { $0.id == selection })
    }

    private func removeSelected() {
        guard let client = model.listedClients.first(where: { $0.id == selection }) else { return }
        remove(client)
    }

    /// For the menu bar icon every app's Live Activity stays hidden, so there's nothing to remove.
    private var canRemove: Bool { model.mode == .selectedApps }

    private func remove(_ client: DetectedClient) {
        guard canRemove else { return }
        model.remove(client)
        if selection == client.id { selection = nil }
    }

    private func subtitle(for client: DetectedClient) -> String? {
        if model.untrustedInControl.contains(where: { $0.id == client.id }) {
            let shown = model.indicator == .liveActivity ? L10n.tr("Live Activity") : L10n.tr("menu bar icon")
            return L10n.tr("Using Protection Override now · %@ showing", shown)
        }
        return Self.lastUsedText(client.lastUsed, locale: model.language.locale)
    }

    private static let lastUsedFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter
    }()

    private static func lastUsedText(_ date: Date?, locale: Locale) -> String? {
        guard let date else { return nil }
        if Date().timeIntervalSince(date) < 90 { return L10n.tr("Using Protection Override now") }
        lastUsedFormatter.locale = locale
        return L10n.tr("Last used %@", lastUsedFormatter.localizedString(for: date, relativeTo: Date()))
    }
}
