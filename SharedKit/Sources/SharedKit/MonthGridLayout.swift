import Foundation

public enum MonthGridLayout {
    /// Semanas del mes que contiene `month`, lunes primero. Cada fila tiene 7 celdas;
    /// las celdas anteriores al día 1 o posteriores al último día son `nil`.
    public static func weeks(forMonth month: Date, calendar: Calendar = .current) -> [[Date?]] {
        let start = calendar.dateInterval(of: .month, for: month)?.start ?? month
        let daysInMonth = calendar.range(of: .day, in: .month, for: start)?.count ?? 30
        // weekday: 1 = domingo ... 7 = sábado. Lo remapeamos a lunes-primero (0...6).
        let weekday = calendar.component(.weekday, from: start)
        let leading = (weekday + 5) % 7

        var cells: [Date?] = Array(repeating: nil, count: leading)
        for offset in 0..<daysInMonth {
            cells.append(calendar.date(byAdding: .day, value: offset, to: start))
        }
        while cells.count % 7 != 0 { cells.append(nil) }

        return stride(from: 0, to: cells.count, by: 7).map { Array(cells[$0..<$0 + 7]) }
    }
}
