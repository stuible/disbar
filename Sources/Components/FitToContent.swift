import SwiftUI

extension View {
    /// Sizes a Form (or other scroll view) to its content, up to `maxHeight`; past that it scrolls.
    /// Grouped Forms don't report an ideal height, so the window would otherwise open at its minimum.
    func fitToContent(maxHeight: CGFloat = .infinity) -> some View {
        modifier(FitToContent(maxHeight: maxHeight))
    }
}

private struct FitToContent: ViewModifier {
    let maxHeight: CGFloat
    @State private var height: CGFloat?

    func body(content: Content) -> some View {
        content
            .onScrollGeometryChange(for: CGFloat.self) { geometry in
                geometry.contentSize.height + geometry.contentInsets.top + geometry.contentInsets.bottom
            } action: { _, newHeight in
                height = newHeight
            }
            .frame(height: height.map { min($0, maxHeight) })
    }
}
