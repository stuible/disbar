import SwiftUI

/// The +/- bar along the bottom of a list's card, as in System Settings › Privacy & Security.
/// SwiftUI has no control for it, and a row of its own can't be this short, so it hangs off the
/// last row (`withAddRemoveBar`).
struct AddRemoveBar: View {
    let onAdd: () -> Void
    let onRemove: () -> Void
    let canRemove: Bool

    var body: some View {
        HStack(spacing: 0) {
            AddRemoveBarButton(title: L10n.tr("Add App"), systemImage: "plus", action: onAdd)
            Divider()
                .frame(height: 14)
            AddRemoveBarButton(title: L10n.tr("Remove App"), systemImage: "minus", action: onRemove)
                .disabled(!canRemove)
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
}
