import Foundation

public struct DayActivity: Equatable, Sendable, Identifiable {
    public let day: Date          // startOfDay
    public let income: Decimal    // Σ ingresos del día
    public let expense: Decimal   // Σ gastos del día
    public var id: Date { day }
    public var hasIncome: Bool { income > 0 }
    public var hasExpense: Bool { expense > 0 }

    public init(day: Date, income: Decimal, expense: Decimal) {
        self.day = day
        self.income = income
        self.expense = expense
    }
}

public enum CalendarMonth {
    /// Actividad (ingreso/gasto) por día del mes que contiene `month`. Solo días con
    /// movimientos; ordenada por día ascendente.
    public static func activity(forMonth month: Date,
                                transactions: [TransactionSnapshot],
                                calendar: Calendar = .current) -> [DayActivity] {
        let monthTxns = transactions.filter {
            calendar.isDate($0.date, equalTo: month, toGranularity: .month)
        }
        let byDay = Dictionary(grouping: monthTxns) { calendar.startOfDay(for: $0.date) }
        return byDay.map { day, items in
            let income = items.filter { $0.type == .income }.reduce(Decimal(0)) { $0 + $1.amount }
            let expense = items.filter { $0.type == .expense }.reduce(Decimal(0)) { $0 + $1.amount }
            return DayActivity(day: day, income: income, expense: expense)
        }
        .sorted { $0.day < $1.day }
    }

    /// Día a seleccionar al abrir/cambiar de mes: hoy si pertenece a `month`; si no, el día
    /// con actividad más reciente; si no hay actividad, `nil`.
    public static func defaultSelectedDay(forMonth month: Date,
                                          today: Date,
                                          activity: [DayActivity],
                                          calendar: Calendar = .current) -> Date? {
        if calendar.isDate(today, equalTo: month, toGranularity: .month) {
            return calendar.startOfDay(for: today)
        }
        return activity.map(\.day).max()
    }
}
