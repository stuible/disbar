import AppKit
import SwiftUI

/// The icon macOS shows in the menu bar for Protection Override: the custom symbol
/// "autonomous-control" from AXVisualSupportAgent. Falls back to an SF Symbol if it moves.
struct MenuBarGlyph: View {
    /// Cropped to the symbol's visible shape: the asset has more empty space above it than below,
    /// which would leave it off center in a frame.
    private static let image: NSImage? = {
        let agent = "/System/Library/PrivateFrameworks/UniversalAccess.framework/Versions/A/Resources/AXVisualSupportAgent.app"
        guard let image = Bundle(path: agent)?.image(forResource: "autonomous-control") else { return nil }
        let cropped = trimmed(image) ?? image
        cropped.isTemplate = true
        return cropped
    }()

    private static func trimmed(_ image: NSImage) -> NSImage? {
        guard image.size.width > 0, image.size.height > 0 else { return nil }
        // The symbol is vector: rasterize at 4x so the trimmed bitmap stays sharp at any size.
        var rect = NSRect(origin: .zero, size: NSSize(width: image.size.width * 4, height: image.size.height * 4))
        guard let cg = image.cgImage(forProposedRect: &rect, context: nil, hints: nil) else { return nil }
        let width = cg.width, height = cg.height
        guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                      bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let data = context.data else { return nil }
        context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
        let pixels = data.assumingMemoryBound(to: UInt8.self)
        var minX = width, maxX = -1, minY = height, maxY = -1
        for y in 0..<height {
            for x in 0..<width where pixels[(y * width + x) * 4 + 3] > 8 {
                minX = min(minX, x); maxX = max(maxX, x); minY = min(minY, y); maxY = max(maxY, y)
            }
        }
        guard maxX >= minX, maxY >= minY,
              let ink = cg.cropping(to: CGRect(x: minX, y: minY, width: maxX - minX + 1, height: maxY - minY + 1))
        else { return nil }
        let scale = CGFloat(width) / image.size.width
        return NSImage(cgImage: ink, size: NSSize(width: CGFloat(ink.width) / scale, height: CGFloat(ink.height) / scale))
    }

    var body: some View {
        if let image = Self.image {
            Image(nsImage: image)
                .resizable()
                .scaledToFit()
                .accessibilityLabel(L10n.tr("Protection Override menu bar icon"))
        } else {
            Image(systemName: "menubar.rectangle")
                .resizable()
                .scaledToFit()
        }
    }
}
