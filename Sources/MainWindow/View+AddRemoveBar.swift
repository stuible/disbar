import SwiftUI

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
