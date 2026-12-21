import Foundation

/// Messages between the app delegate, menus, and the window's views.
extension Notification.Name {
    static let disbarShowPermissions = Notification.Name("DisbarShowPermissions")
    static let disbarWindowWillClose = Notification.Name("DisbarWindowWillClose")
    static let disbarShowSettings = Notification.Name("DisbarShowSettings")
    static let disbarAccessGranted = Notification.Name("DisbarAccessGranted")
}
