import Foundation
import notify
import os

/// Bridges KVO on `UserDefaults` for `DisplayInUseState`, passing the new `Data?` directly so
/// callers avoid re-allocating `UserDefaults` or re-reading preferences on every tick.
final class DisplayInUseStateObserver: NSObject, @unchecked Sendable {
    private static let keyPath = "DisplayInUseState"
    private let defaults: UserDefaults
    private let onChange: @Sendable (Data?) -> Void
    private let active = OSAllocatedUnfairLock(initialState: true)
    private var context = 0

    init(defaults: UserDefaults, onChange: @escaping @Sendable (Data?) -> Void) {
        self.defaults = defaults
        self.onChange = onChange
        super.init()
        defaults.addObserver(self, forKeyPath: Self.keyPath, options: [.new], context: &context)
    }

    func invalidate() {
        let shouldRemove = active.withLock { isActive -> Bool in
            defer { isActive = false }
            return isActive
        }
        guard shouldRemove else { return }
        defaults.removeObserver(self, forKeyPath: Self.keyPath, context: &context)
    }

    deinit {
        invalidate()
    }

    override func observeValue(
        forKeyPath keyPath: String?,
        of object: Any?,
        change: [NSKeyValueChangeKey: Any]?,
        context: UnsafeMutableRawPointer?
    ) {
        guard context == &self.context else {
            super.observeValue(forKeyPath: keyPath, of: object, change: change, context: context)
            return
        }
        onChange(change?[.newKey] as? Data)
    }
}
