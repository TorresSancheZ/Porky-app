import Foundation

public enum MonthYearRange {
    /// Rango de años para el selector: acotado a los datos (año del primer
    /// movimiento, o año actual si no hay) … año actual + 1, extendido para
    /// contener siempre el año de `selected`.
    public static func years(earliest: Date?, selected: Date, now: Date = .now,
                             calendar: Calendar = .current) -> ClosedRange<Int> {
        let selectedYear = calendar.component(.year, from: selected)
        let nowYear = calendar.component(.year, from: now)
        let baseLower = earliest.map { calendar.component(.year, from: $0) } ?? nowYear
        let lower = min(baseLower, selectedYear)
        let upper = max(nowYear + 1, selectedYear)
        return lower...upper
    }
}
