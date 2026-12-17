import Foundation

public enum AutoBackupPolicy {
    public static func shouldRun(lastRun: Date?, now: Date, calendar: Calendar = .current) -> Bool {
        guard let lastRun else { return true }
        return !calendar.isDate(lastRun, inSameDayAs: now)
    }

    public static func autoBackupFilename(for date: Date, calendar: Calendar = .current) -> String {
        "Porky-backup-auto-\(dateStamp(date, calendar: calendar)).json"
    }

    public static func filesToPrune(existing: [String], keeping: Int) -> [String] {
        guard keeping >= 0 else { return [] }
        let autos = existing.filter(isAutoBackupName).sorted()
        guard autos.count > keeping else { return [] }
        return Array(autos.dropLast(keeping))
    }

    private static func isAutoBackupName(_ name: String) -> Bool {
        name.wholeMatch(of: /Porky-backup-auto-\d{4}-\d{2}-\d{2}\.json/) != nil
    }

    private static func dateStamp(_ date: Date, calendar: Calendar) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.calendar = calendar
        f.timeZone = calendar.timeZone
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }
}
