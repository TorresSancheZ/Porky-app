import Foundation

public struct DailyAmount: Equatable, Sendable, Identifiable {
    public let day: Date
    public let expense: Decimal
    public var id: Date { day }

    public init(day: Date, expense: Decimal) {
        self.day = day
        self.expense = expense
    }
}

public struct MonthlySummary: Equatable, Sendable {
    public let month: Date                       // inicio del mes
    public let totalIncome: Decimal
    public let totalExpense: Decimal
    public let expenseByCategory: [UUID: Decimal]
    public let dailyExpense: [DailyAmount]

    public init(month: Date, totalIncome: Decimal, totalExpense: Decimal,
                expenseByCategory: [UUID: Decimal], dailyExpense: [DailyAmount]) {
        self.month = month
        self.totalIncome = totalIncome
        self.totalExpense = totalExpense
        self.expenseByCategory = expenseByCategory
        self.dailyExpense = dailyExpense
    }

    public var balance: Decimal { totalIncome - totalExpense }

    /// Porcentaje (0...1) del gasto total que representa una categoría.
    public func expensePercent(of categoryID: UUID) -> Double {
        guard totalExpense > 0, let amount = expenseByCategory[categoryID] else { return 0 }
        return (amount as NSDecimalNumber).doubleValue / (totalExpense as NSDecimalNumber).doubleValue
    }
}
