import SwiftUI

/// One choice: the thumbnail, with the accent ring when selected (or the focus ring when focused
/// with the keyboard, since the plain button style draws none), and its name. Dims when disabled.
struct IndicatorChoice: View {
    let indicator: Indicator
    let selected: Bool
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.isFocused) private var isFocused

    private var ringColor: Color {
        if selected { return .accentColor }
        return isFocused ? Color(nsColor: .keyboardFocusIndicatorColor) : .clear
    }

    var body: some View {
        VStack(spacing: 5) {
            IndicatorThumbnail(indicator: indicator)
                .padding(3)
                .overlay {
                    RoundedRectangle(cornerRadius: 9)
                        .strokeBorder(ringColor, lineWidth: 2)
                }
            Text(indicator.title)
                .font(.subheadline)
                .fontWeight(selected ? .semibold : .regular)
                .foregroundStyle(selected ? .primary : .secondary)
        }
        .opacity(isEnabled ? 1 : 0.5)
        .contentShape(.rect)
    }
}
