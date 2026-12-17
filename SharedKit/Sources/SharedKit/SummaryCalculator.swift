import Foundation

public enum SummaryCalculator {
    /// Resumen del mes que contiene `month`. Filtra los movimientos a ese mes natural.
    public static func summary(forMonth month: Date, transactions: [TransactionSnapshot],
                               calendar: Calendar = .current) -> MonthlySummary {
        PorkySignpost.measure("SummaryCalc") {
            let startOfMonth = calendar.dateInterval(of: .month, for: month)?.start ?? month
            let monthTxns = transactions.filter {
                calendar.isDate($0.date, equalTo: month, toGranularity: .month)
            }

            let income = monthTxns.filter { $0.type == .income }
                .reduce(Decimal(0)) { $0 + $1.amount }
            let expense = monthTxns.filter { $0.type == .expense }
                .reduce(Decimal(0)) { $0 + $1.amount }
            let byCategory = FinanceCalculator.totalExpensesByCategory(monthTxns)

            let expenseTxns = monthTxns.filter { $0.type == .expense }
            let byDay = Dictionary(grouping: expenseTxns) { calendar.startOfDay(for: $0.date) }
            let daily = byDay.map { day, items in
                DailyAmount(day: day, expense: items.reduce(Decimal(0)) { $0 + $1.amount })
            }
            .sorted { $0.day < $1.day }

            return MonthlySummary(month: startOfMonth, totalIncome: income, totalExpense: expense,
                                  expenseByCategory: byCategory, dailyExpense: daily)
        }
    }

    /// Variación del gasto del mes actual frente al anterior (p. ej. -0.15 = 15% menos).
    /// `nil` si el mes anterior no tuvo gasto (no hay base de comparación).
    public static func expenseChangePercent(current: Decimal, previous: Decimal) -> Double? {
        guard previous > 0 else { return nil }
        let diff = (current - previous) as NSDecimalNumber
        return diff.doubleValue / (previous as NSDecimalNumber).doubleValue
    }

    /// Serie de balances mensuales (ingresos − gastos) de los últimos `count` meses
    /// terminando en el mes de `endingAt`, en orden cronológico (el último = mes de `endingAt`).
    /// Meses sin movimientos aportan balance 0. `count <= 0` devuelve `[]`.
    public static func monthlyBalanceSeries(endingAt month: Date, count: Int,
                                            transactions: [TransactionSnapshot],
                                            calendar: Calendar = .current) -> [Decimal] {
        guard count > 0 else { return [] }
        return (0..<count).reversed().map { monthsBack in
            let m = calendar.date(byAdding: .month, value: -monthsBack, to: month) ?? month
            return summary(forMonth: m, transactions: transactions, calendar: calendar).balance
        }
    }
}
