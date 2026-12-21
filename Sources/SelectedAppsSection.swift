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
                FormRowLabel(title: "Trust new apps automatically",
                             subtitle: "Off: apps Disbar hasn't seen yet show \(model.indicator.noun).")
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
                    if canRemove { Button("Remove from List") { remove(client) } }
                }
                .accessibilityAddTraits(selection == client.id ? .isSelected : [])
                .accessibilityActions {
                    if canRemove { Button("Remove from List") { remove(client) } }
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
            Text("Trusted Apps")
        } footer: {
            Text("Turn an app on to trust it. Trusted apps never show an indicator.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .onChange(of: focusedClient) { _, id in
            if let id { selection = id }
        }
        // Without access, changes here couldn't be saved (or, for the menu bar icon, applied).
        .disabled(!model.preferencesAccess || (model.indicator == .menuBarIcon && !model.controlCenterAccess))
    }

    /// The +/- bar along the bottom of the card, as in System Settings › Privacy & Security. SwiftUI
    /// has no control for it, and a row of its own can't be this short, so it hangs off the last row.
    private var addRemoveBar: some View {
        HStack(spacing: 0) {
            barButton("Add App", systemImage: "plus", action: model.addApp)
            Divider()
                .frame(height: 14)
            barButton("Remove App", systemImage: "minus") {
                guard let client = model.listedClients.first(where: { $0.id == selection }) else { return }
                remove(client)
            }
            .disabled(!canRemove || !model.listedClients.contains { $0.id == selection })
            Spacer()
        }
        .padding(.horizontal, 4)
        .frame(height: 23)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.fill.quaternary)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(.separator)
                .frame(height: 1)
        }
        // Clicks on the bar's empty space shouldn't select the row it hangs off.
        .contentShape(.rect)
        .onTapGesture {}
    }

    /// For the menu bar icon every app's Live Activity stays hidden, so there's nothing to remove.
    private var canRemove: Bool { model.mode == .selectedApps }

    private func remove(_ client: DetectedClient) {
        guard canRemove else { return }
        model.remove(client)
        if selection == client.id { selection = nil }
    }

    private func barButton(_ title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(title, systemImage: systemImage, action: action)
            .labelStyle(.iconOnly)
            .font(.system(size: 13, weight: .medium))
            .frame(width: 28, height: 24)
            .contentShape(.rect)
            .buttonStyle(.borderless)
    }

    private func subtitle(for client: DetectedClient) -> String? {
        if model.untrustedInControl.contains(where: { $0.id == client.id }) {
            let shown = model.indicator == .liveActivity ? "Live Activity" : "menu bar icon"
            return "Using Protection Override now · \(shown) showing"
        }
        return Self.lastUsedText(client.lastUsed)
    }

    private static let lastUsedFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter
    }()

    private static func lastUsedText(_ date: Date?) -> String? {
        guard let date else { return nil }
        if Date().timeIntervalSince(date) < 90 { return "Using Protection Override now" }
        return "Last used \(lastUsedFormatter.localizedString(for: date, relativeTo: Date()))"
    }
}

private extension View {
    /// Puts `bar` under this row, reaching past the row's padding to the card's edges (macOS grouped
    /// Forms ignore listRowInsets). The row's own padding is 10 pt on each side.
    @ViewBuilder
    func withAddRemoveBar(_ bar: (some View)?) -> some View {
        if let bar {
            VStack(spacing: 0) {
                self
                bar
                    .padding(.top, 10)
                    .padding(.horizontal, -10)
                    .padding(.bottom, -10)
            }
        } else {
            self
        }
    }
}
