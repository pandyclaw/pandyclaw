import Foundation
import UserNotifications

class NotificationService {
    static let shared = NotificationService()

    private init() {}

    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if let error = error {
                print("Notification permission error: \(error.localizedDescription)")
            }
        }
    }

    func scheduleNewReviewNotification(authorName: String, platform: Platform, delay: TimeInterval = 5) {
        let content = UNMutableNotificationContent()
        content.title = "New Review Received"
        content.body = "\(authorName) left a review on \(platform.rawValue)"
        content.sound = .default
        content.badge = 1

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: delay, repeats: false)
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    func schedulePendingReminder(count: Int) {
        guard count > 0 else { return }

        let content = UNMutableNotificationContent()
        content.title = "Pending Reviews"
        content.body = "You have \(count) review\(count == 1 ? "" : "s") waiting for a response"
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 3600, repeats: false)
        let request = UNNotificationRequest(
            identifier: "pending-reminder",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    func clearBadge() {
        UNUserNotificationCenter.current().setBadgeCount(0)
    }
}
