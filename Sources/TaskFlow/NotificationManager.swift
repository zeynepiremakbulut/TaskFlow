import AppKit
import Foundation
import UserNotifications

@MainActor
final class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()

    private override init() {
        super.init()
    }

    func configureDelegate() {
        guard isBundledApp else { return }
        UNUserNotificationCenter.current().delegate = self
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .list, .sound])
    }

    private var isBundledApp: Bool {
        Bundle.main.bundleIdentifier != nil
    }

    func getAuthorizationStatus() async -> UNAuthorizationStatus {
        guard isBundledApp else { return .notDetermined }
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        return settings.authorizationStatus
    }

    func requestPermissionIfNeeded() async -> Bool {
        guard isBundledApp else { return false }
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional:
            return true
        case .notDetermined:
            do {
                return try await center.requestAuthorization(options: [.alert, .sound, .badge])
            } catch {
                return false
            }
        default:
            return false
        }
    }

    func openSystemNotificationSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.Notifications-Settings.extension") {
            NSWorkspace.shared.open(url)
        }
    }

    func sendTestNotification(pendingCount: Int) async -> Bool {
        guard isBundledApp else { return false }
        let granted = await requestPermissionIfNeeded()
        guard granted else { return false }

        let content = UNMutableNotificationContent()
        content.title = "TaskFlow Hatırlatma"
        content.body = pendingCount > 0
            ? "Şu anda bekleyen \(pendingCount) görevin var. İyi çalışmalar!"
            : "Tüm görevlerin tamamlandı! Harika gidiyorsun."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 2, repeats: false)
        let request = UNNotificationRequest(
            identifier: "taskflow-test-\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )
        try? await UNUserNotificationCenter.current().add(request)
        return true
    }

    func syncNotifications(tasks: [TaskItem], profile: UserProfile) {
        guard isBundledApp else { return }
        Task {
            let center = UNUserNotificationCenter.current()
            center.removeAllPendingNotificationRequests()

            guard profile.notificationsEnabled else { return }
            let granted = await requestPermissionIfNeeded()
            guard granted else { return }

            let now = Date()

            // 1. Per-task deadline and periodic reminders
            for task in tasks where task.status != .done {
                if task.deadlineReminderEnabled {
                    let remindAt = task.dueDate.addingTimeInterval(-15 * 60)
                    let fireDate = remindAt > now ? remindAt : (task.dueDate > now ? task.dueDate : nil)
                    if let fireDate {
                        let content = UNMutableNotificationContent()
                        content.title = "Yaklaşan Görev: \(task.title)"
                        content.body = "\(task.projectName) • \(task.dueDate.formatted(date: .omitted, time: .shortened)) (\(task.priority.rawValue) Priority)"
                        content.sound = .default

                        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
                        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
                        let req = UNNotificationRequest(
                            identifier: "task-deadline-\(task.id.uuidString)",
                            content: content,
                            trigger: trigger
                        )
                        try? await center.add(req)
                    }
                }

                if task.periodicReminderEnabled {
                    let content = UNMutableNotificationContent()
                    content.title = "Görev Hatırlatması: \(task.title)"
                    content.body = "\(task.projectName) • Durum: \(task.status.rawValue) • Bitiş: \(task.dueDate.formatted(date: .abbreviated, time: .shortened))"
                    content.sound = .default

                    let interval = TimeInterval(max(1, task.periodicIntervalHours) * 3600)
                    let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: true)
                    let req = UNNotificationRequest(
                        identifier: "task-periodic-\(task.id.uuidString)",
                        content: content,
                        trigger: trigger
                    )
                    try? await center.add(req)
                }
            }

            // 2. Global optional periodic check-in notification
            if profile.periodicRemindersEnabled {
                let pending = tasks.filter { $0.status != .done }.count
                let content = UNMutableNotificationContent()
                content.title = "TaskFlow • Çalışma Kontrolü"
                content.body = pending > 0
                    ? "Bugün tamamlanmayı bekleyen \(pending) görevin var. Odaklanmaya hazır mısın?"
                    : "Bekleyen görevin yok, yeni bir çalışma hedefi ekleyebilirsin!"
                content.sound = .default

                let interval = TimeInterval(max(1, profile.reminderIntervalHours) * 3600)
                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: true)
                let req = UNNotificationRequest(
                    identifier: "taskflow-periodic-checkin",
                    content: content,
                    trigger: trigger
                )
                try? await center.add(req)
            }
        }
    }
}
