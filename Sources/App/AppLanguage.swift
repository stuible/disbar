import Foundation

/// Display language for Disbar's UI: follow macOS, or override with a bundled localization.
nonisolated enum AppLanguage: String, CaseIterable, Identifiable, Sendable {
    case system
    case english = "en"
    case simplifiedChinese = "zh-Hans"

    static let supportedCodes = ["en", "zh-Hans"]
    private static let key = "appLanguage"

    var id: Self { self }

    var resolvedCode: String {
        switch self {
        case .system:
            Bundle.preferredLocalizations(from: Self.supportedCodes).first ?? "en"
        case .english, .simplifiedChinese:
            rawValue
        }
    }

    var locale: Locale {
        switch self {
        case .system: .autoupdatingCurrent
        case .english, .simplifiedChinese: Locale(identifier: rawValue)
        }
    }

    var displayName: String {
        switch self {
        case .system: L10n.tr("System Default")
        case .english: "English"
        case .simplifiedChinese: "简体中文"
        }
    }

    static var saved: AppLanguage {
        get { UserDefaults.standard.string(forKey: key).flatMap(Self.init) ?? .system }
        set {
            if newValue == .system {
                UserDefaults.standard.removeObject(forKey: key)
            } else {
                UserDefaults.standard.set(newValue.rawValue, forKey: key)
            }
        }
    }
}
