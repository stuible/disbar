import Foundation

/// The Trusted Apps list for the menu bar icon (Live Activity hidden for every app, icon shown only
/// while an untrusted app uses Protection Override). For the Live Activity, trust is the app's own
/// hidden flag in com.apple.universalaccess; this set mirrors it so switching keeps the list.
enum TrustStore {
    private static let trustedKey = "trustedProtectionOverrideClients"
    private static let seenKey = "trustSeenProtectionOverrideClients"

    /// An app counts as in control while it used Protection Override within this many seconds
    /// (macOS refreshes DisplayInUseState every few seconds while an app uses it).
    static let inControlWindow: TimeInterval = 90

    static var hasTrusted: Bool { UserDefaults.standard.object(forKey: trustedKey) != nil }

    static var trusted: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: trustedKey) ?? []) }
        set { UserDefaults.standard.set(Array(newValue).sorted(), forKey: trustedKey) }
    }

    /// Apps already seen while showing the menu bar icon for untrusted apps, so new ones can be told apart.
    static var seen: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: seenKey) ?? []) }
        set { UserDefaults.standard.set(Array(newValue).sorted(), forKey: seenKey) }
    }

    static func setTrusted(_ isTrusted: Bool, _ id: String) {
        var ids = trusted
        if isTrusted { ids.insert(id) } else { ids.remove(id) }
        trusted = ids
    }

    /// Records apps seen for the first time. With "Trust new apps automatically" on, they're trusted.
    static func noteSeen(_ clients: [DetectedClient], autoTrust: Bool) {
        let ids = Set(clients.map(\.id))
        let known = seen
        let new = ids.subtracting(known)
        guard !new.isEmpty else { return }
        if autoTrust { trusted = trusted.union(new) }
        seen = known.union(new)
    }

    static func isInControl(_ client: DetectedClient, now: Date = Date(), tapOwners: Set<String> = []) -> Bool {
        if tapOwners.contains(client.id) { return true }
        guard let used = client.lastUsed else { return false }
        return now.timeIntervalSince(used) < inControlWindow
    }

    /// Apps using Protection Override right now that aren't trusted (Disbar itself never counts).
    static func untrustedInControl(_ clients: [DetectedClient], trusted: Set<String>, now: Date = Date(),
                                   tapOwners: Set<String> = []) -> [DetectedClient] {
        let me = Bundle.main.bundleIdentifier
        return clients.filter { client in
            client.id != me && !trusted.contains(client.id) && isInControl(client, now: now, tapOwners: tapOwners)
        }
    }
}
