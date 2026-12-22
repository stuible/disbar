import Foundation

/// Resolves localized strings from the active language's `.lproj` bundle, falling back to English
/// keys when running outside an app bundle (such as in tests).
nonisolated enum L10n {
    static func bundle(for language: AppLanguage = AppLanguage.saved) -> Bundle {
        if let path = Bundle.main.path(forResource: language.resolvedCode, ofType: "lproj"),
           let localizedBundle = Bundle(path: path) {
            return localizedBundle
        }
        return .main
    }

    static func tr(_ key: String) -> String {
        bundle().localizedString(forKey: key, value: key, table: "Localizable")
    }

    static func tr(_ key: String, _ args: CVarArg...) -> String {
        String(format: tr(key), locale: AppLanguage.saved.locale, arguments: args)
    }
}
