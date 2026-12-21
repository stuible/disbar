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
            AddRemoveBarButton(title: "Add App", systemImage: "plus", action: onAdd)
            Divider()
                .frame(height: 14)
            AddRemoveBarButton(title: "Remove App", systemImage: "minus", action: onRemove)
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

extension View {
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
