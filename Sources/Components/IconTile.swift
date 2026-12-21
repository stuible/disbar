import SwiftUI

/// A System Settings-style row icon: a white symbol on a 20 pt rounded square of an accent color.
struct IconTile: View {
    enum Symbol {
        case system(String)
        case menuBarGlyph
    }

    let symbol: Symbol
    let color: Color

    init(_ systemName: String, color: Color) {
        self.symbol = .system(systemName)
        self.color = color
    }

    init(_ symbol: Symbol, color: Color) {
        self.symbol = symbol
        self.color = color
    }

    var body: some View {
        RoundedRectangle(cornerRadius: 5)
            .fill(color.gradient)
            .frame(width: 20, height: 20)
            .overlay {
                Group {
                    switch symbol {
                    case .system(let name):
                        Image(systemName: name)
                            .font(.system(size: 11, weight: .semibold))
                    case .menuBarGlyph:
                        MenuBarGlyph()
                            .frame(width: 13, height: 13)
                    }
                }
                .foregroundStyle(.white)
            }
            .accessibilityHidden(true)
    }
}
