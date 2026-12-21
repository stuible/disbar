import SwiftUI

/// Picks what appears while an app uses Protection Override, with a small picture of the menu bar
/// for each choice, like System Settings › Appearance.
struct IndicatorPicker: View {
    let selection: Indicator
    let onSelect: (Indicator) -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ForEach(Indicator.allCases) { indicator in
                let selected = indicator == selection
                Button {
                    onSelect(indicator)
                } label: {
                    IndicatorChoice(indicator: indicator, selected: selected)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(indicator.title)
                .accessibilityAddTraits(selected ? [.isSelected] : [])
            }
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Protection Override Indicator")
    }
}

/// One choice: the thumbnail, with the accent ring when selected (or the focus ring when focused
/// with the keyboard, since the plain button style draws none), and its name. Dims when disabled.
private struct IndicatorChoice: View {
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

/// A strip of desktop with the menu bar: nothing, the fallback icon, or the Live Activity's count.
/// The clock shows the real time.
struct IndicatorThumbnail: View {
    let indicator: Indicator
    @Environment(\.colorScheme) private var colorScheme

    private var isDark: Bool { colorScheme == .dark }
    private var itemColor: Color { isDark ? .white : .black }

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .center, spacing: 11) {
                Spacer(minLength: 0)
                if indicator == .liveActivity {
                    HStack(alignment: .center, spacing: 3) {
                        MenuBarGlyph()
                            .frame(height: 11)
                        Text("1")
                            .font(.system(size: 11, weight: .semibold))
                            .monospacedDigit()
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 6)
                    .frame(height: 17)
                    .background(.black, in: .capsule)
                }
                if indicator == .menuBarIcon {
                    MenuBarGlyph()
                        .frame(height: 14)
                        .foregroundStyle(itemColor)
                }
                TimelineView(.everyMinute) { context in
                    Text(context.date, format: .dateTime.hour().minute())
                        .font(.system(size: 11, weight: .medium))
                        .monospacedDigit()
                        .foregroundStyle(itemColor)
                }
            }
            .lineLimit(1)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 7)
            .frame(maxWidth: .infinity, minHeight: 22, maxHeight: 22, alignment: .center)
            .background(isDark ? Color.black.opacity(0.3) : Color.white.opacity(0.55))
            Spacer(minLength: 0)
        }
        .frame(height: 46)
        .frame(maxWidth: .infinity)
        .background {
            LinearGradient(colors: isDark ? [Color(red: 0.17, green: 0.30, blue: 0.49), Color(red: 0.29, green: 0.18, blue: 0.42)]
                                          : [Color(red: 0.66, green: 0.78, blue: 0.94), Color(red: 0.89, green: 0.79, blue: 0.93)],
                           startPoint: .top, endPoint: .bottom)
        }
        .clipShape(.rect(cornerRadius: 6))
        .accessibilityHidden(true)
    }
}
