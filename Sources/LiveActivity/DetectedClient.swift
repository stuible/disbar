import AppKit
import CoreFoundation
import CoreGraphics
import Darwin
import Foundation
import notify

struct DetectedClient: Identifiable, Hashable, Sendable {
    let id: String // Client identifier passed to _AXAPIUsage* (bundle ID or executable path)
    let displayName: String
    var isLiveActivityHidden: Bool
    /// The app's bundle, when macOS reported one, for its icon.
    var bundlePath: String? = nil
    /// When the app last used Protection Override, as far as Disbar has seen.
    var lastUsed: Date? = nil
}
