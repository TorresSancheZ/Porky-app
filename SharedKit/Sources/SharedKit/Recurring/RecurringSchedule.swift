import Foundation

public enum RecurringFrequency: String, Codable, Sendable { case monthly, weekly, yearly }
public enum RecurringEndKind: String, Codable, Sendable { case never, untilDate, occurrences }

public enum RecurringSchedule {
    public static func dueOccurrences(startDate: Date, frequency: RecurringFrequency,
                                      endKind: RecurringEndKind, endDate: Date?, maxOccurrences: Int?,
                                      after lastPreparedThrough: Date?, upTo now: Date,
                                      calendar: Calendar = .current) -> [Date] {
        var result: [Date] = []
        var i = 0
        while true {
            if endKind == .occurrences, let n = maxOccurrences, i >= n { break }
            let occ = occurrence(i, startDate: startDate, frequency: frequency, calendar: calendar)
            if endKind == .untilDate, let end = endDate, occ > end { break }
            if occ > now { break }
            if lastPreparedThrough == nil || occ > lastPreparedThrough! { result.append(occ) }
            i += 1
        }
        return result
    }

    public static func nextOccurrence(startDate: Date, frequency: RecurringFrequency,
                                      endKind: RecurringEndKind, endDate: Date?, maxOccurrences: Int?,
                                      after: Date, calendar: Calendar = .current) -> Date? {
        var i = 0
        while true {
            if endKind == .occurrences, let n = maxOccurrences, i >= n { return nil }
            let occ = occurrence(i, startDate: startDate, frequency: frequency, calendar: calendar)
            if endKind == .untilDate, let end = endDate, occ > end { return nil }
            if occ > after { return occ }
            i += 1
        }
    }

    public static func upcomingOccurrences(startDate: Date, frequency: RecurringFrequency,
                                           endKind: RecurringEndKind, endDate: Date?, maxOccurrences: Int?,
                                           after: Date, count: Int, calendar: Calendar = .current) -> [Date] {
        guard count > 0 else { return [] }
        var result: [Date] = []
        var i = 0
        while result.count < count {
            if endKind == .occurrences, let n = maxOccurrences, i >= n { break }
            let occ = occurrence(i, startDate: startDate, frequency: frequency, calendar: calendar)
            if endKind == .untilDate, let end = endDate, occ > end { break }
            if occ > after { result.append(occ) }
            i += 1
        }
        return result
    }

    static func occurrence(_ index: Int, startDate: Date, frequency: RecurringFrequency,
                           calendar: Calendar) -> Date {
        switch frequency {
        case .weekly:
            let d = calendar.date(byAdding: .day, value: index * 7, to: startDate)!
            return calendar.startOfDay(for: d)
        case .monthly:
            return clampedDate(monthsToAdd: index, yearsToAdd: 0, startDate: startDate, calendar: calendar)
        case .yearly:
            return clampedDate(monthsToAdd: 0, yearsToAdd: index, startDate: startDate, calendar: calendar)
        }
    }

    private static func clampedDate(monthsToAdd: Int, yearsToAdd: Int, startDate: Date,
                                    calendar: Calendar) -> Date {
        let sc = calendar.dateComponents([.year, .month, .day], from: startDate)
        let anchorDay = sc.day!
        let firstOfStart = calendar.date(from: DateComponents(year: sc.year, month: sc.month, day: 1))!
        let target = calendar.date(byAdding: DateComponents(year: yearsToAdd, month: monthsToAdd),
                                   to: firstOfStart)!
        let daysInMonth = calendar.range(of: .day, in: .month, for: target)!.count
        let tc = calendar.dateComponents([.year, .month], from: target)
        let date = calendar.date(from: DateComponents(year: tc.year, month: tc.month,
                                                      day: min(anchorDay, daysInMonth)))!
        return calendar.startOfDay(for: date)
    }
}
