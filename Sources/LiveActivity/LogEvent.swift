import Foundation

/// What a line of the unified log means to Disbar.
enum LogEvent: Equatable, Sendable {
    /// MenuBarAgent reports a Live Activity as active.
    case liveActivityActive
    /// AXVisualSupportAgent is showing its fallback menu bar icon.
    case menuExtraShown
    /// MenuBarAgent registered a scene for the fallback icon. Snapshot variants also come back
    /// when Disbar's own live flip allows the icon for a moment.
    case statusItemRegistered(isSnapshot: Bool)
    /// MenuBarAgent dropped a scene of the fallback icon.
    case statusItemUnregistered
    /// Control Center's allowlist changed.
    case trackedPreferencesChanged
}
