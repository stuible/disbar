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
        .accessibilityLabel(L10n.tr("Protection Override Indicator"))
    }
}
