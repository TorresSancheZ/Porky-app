import Foundation

public enum FinanceCalculator {
    /// Saldo = saldo inicial + ingresos − gastos.
    public static func currentBalance(initialBalance: Decimal, transactions: [TransactionSnapshot]) -> Decimal {
        transactions.reduce(initialBalance) { partial, txn in
            switch txn.type {
            case .income:  partial + txn.amount
            case .expense: partial - txn.amount
            }
        }
    }

    /// Suma de gastos agrupados por categoría. Ignora ingresos y movimientos sin categoría.
    public static func totalExpensesByCategory(_ transactions: [TransactionSnapshot]) -> [UUID: Decimal] {
        var result: [UUID: Decimal] = [:]
        for txn in transactions where txn.type == .expense {
            guard let id = txn.categoryID else { continue }
            result[id, default: 0] += txn.amount
        }
        return result
    }
}
