//
//  StageAlerts.swift
//  OpenParliament
//
//  Local notifications for followed bills that move to a new stage. The app
//  has no push server: changes are found when the store loads, and an alert
//  is posted from the device itself. Alerts are opt-in from Settings.
//

import Foundation
import UserNotifications

enum StageAlerts {

    /// `@AppStorage` key for the user's choice.
    static let enabledKey = "stageAlertsEnabled"

    static var isEnabled: Bool {
        UserDefaults.standard.bool(forKey: enabledKey)
    }

    /// Asks for permission to show alerts. Returns whether they are allowed.
    static func requestAuthorization() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    /// Posts one alert per update, if the user has turned alerts on.
    static func post(_ updates: [StageUpdate]) {
        guard isEnabled, !updates.isEmpty else { return }
        let center = UNUserNotificationCenter.current()
        for update in updates {
            let content = UNMutableNotificationContent()
            content.title = update.to == .enacted ? "A bill you follow is now law" : "A bill you follow moved"
            content.subtitle = update.billTitle
            content.body = update.summary
            content.sound = .default
            content.userInfo = ["billID": update.billID]
            let request = UNNotificationRequest(identifier: "stage-\(update.id)", content: content, trigger: nil)
            center.add(request)
        }
    }
}

/// Shows alerts as banners even while the app is open, since that is when
/// the store usually finds a change. Not tied to the main actor: the system
/// calls the delegate on a queue of its choosing, and it holds no state.
nonisolated final class NotificationPresenter: NSObject, UNUserNotificationCenterDelegate, @unchecked Sendable {
    static let shared = NotificationPresenter()

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }
}
