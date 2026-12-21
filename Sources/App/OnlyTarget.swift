import AppKit
import Foundation

/// Lets the Open panel enable only the one file or folder Disbar asked for.
@MainActor
final class OnlyTarget: NSObject, NSOpenSavePanelDelegate {
    let path: String
    init(path: String) { self.path = path }

    func panel(_ sender: Any, shouldEnable url: URL) -> Bool {
        // Only the target, and (when the panel opens inside it) the folder itself.
        url.standardizedFileURL.path == path
    }
}
