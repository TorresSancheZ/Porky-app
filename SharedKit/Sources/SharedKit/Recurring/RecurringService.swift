import Foundation
import SwiftData

public enum RecurringService {
    @MainActor
    public static func prepareDue(context: ModelContext, now: Date = .now) throws {
        let rules = try context.fetch(FetchDescriptor<RecurringRule>())
        var changed = false
        for rule in rules where !rule.isPaused {
            let dates = RecurringSchedule.dueOccurrences(
                startDate: rule.startDate, frequency: rule.frequency,
                endKind: rule.endKind, endDate: rule.endDate, maxOccurrences: rule.maxOccurrences,
                after: rule.lastPreparedThrough, upTo: now)
            guard !dates.isEmpty else { continue }
            for due in dates {
                context.insert(PendingRecurrence(
                    dueDate: due, amount: rule.amount, type: rule.type, currencyCode: rule.currencyCode,
                    note: rule.note, category: rule.category, account: rule.account, rule: rule))
            }
            rule.lastPreparedThrough = now
            changed = true
        }
        if changed { try context.save() }
    }
}
