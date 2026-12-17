// Porky/Features/Ajustes/RecurringNotificationScheduler.swift
import Foundation
import SwiftData
import SharedKit
import UserNotifications

enum ReminderKeys {
    static let enabled = "recurringRemindersEnabled"
    static let hour = "recurringReminderHour"
    static let minute = "recurringReminderMinute"
    static let idPrefix = "recurring-"
    static let scheduleAhead = 3
}

@MainActor
enum RecurringNotificationScheduler {
    private static var defaults: UserDefaults { .standard }
    private static var center: UNUserNotificationCenter { .current() }

    static func requestPermissionAndEnable(context: ModelContext) async -> Bool {
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        defaults.set(granted, forKey: ReminderKeys.enabled)
        if granted { await reconcile(context: context) }
        return granted
    }

    static func disable() async {
        defaults.set(false, forKey: ReminderKeys.enabled)
        await cancelAll()
    }

    // Si el permiso se revocó en Ajustes de iOS, deja el toggle apagado.
    static func refreshEnabledState() async {
        let status = await center.notificationSettings().authorizationStatus
        if status != .authorized, defaults.bool(forKey: ReminderKeys.enabled) {
            defaults.set(false, forKey: ReminderKeys.enabled)
            await cancelAll()
        }
    }

    static func reconcile(context: ModelContext) async {
        await cancelAll()
        guard defaults.bool(forKey: ReminderKeys.enabled) else { return }
        guard await center.notificationSettings().authorizationStatus == .authorized else { return }

        let hour = defaults.object(forKey: ReminderKeys.hour) as? Int ?? 9
        let minute = defaults.object(forKey: ReminderKeys.minute) as? Int ?? 0
        let cal = Calendar.current
        let rules = (try? context.fetch(FetchDescriptor<RecurringRule>())) ?? []
        for rule in rules where !rule.isPaused {
            let dates = RecurringSchedule.upcomingOccurrences(
                startDate: rule.startDate, frequency: rule.frequency, endKind: rule.endKind,
                endDate: rule.endDate, maxOccurrences: rule.maxOccurrences,
                after: cal.startOfDay(for: .now).addingTimeInterval(-1), count: ReminderKeys.scheduleAhead)
            for due in dates {
                var comps = cal.dateComponents([.year, .month, .day], from: due)
                comps.hour = hour
                comps.minute = minute
                let content = UNMutableNotificationContent()
                let concepto = (rule.note?.isEmpty == false) ? rule.note! : (rule.category?.name ?? "Recurrente")
                content.title = "Hoy toca: \(concepto)"
                content.body = "\(MoneyFormat.string(rule.amount)) — confírmalo en Porky"
                content.sound = .default
                let request = UNNotificationRequest(
                    identifier: "\(ReminderKeys.idPrefix)\(rule.id.uuidString)-\(stamp(due, cal))",
                    content: content,
                    trigger: UNCalendarNotificationTrigger(dateMatching: comps, repeats: false))
                try? await center.add(request)
            }
        }
    }

    private static func cancelAll() async {
        let ids = await center.pendingNotificationRequests()
            .map(\.identifier).filter { $0.hasPrefix(ReminderKeys.idPrefix) }
        center.removePendingNotificationRequests(withIdentifiers: ids)
    }

    private static func stamp(_ date: Date, _ cal: Calendar) -> String {
        let c = cal.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
}
