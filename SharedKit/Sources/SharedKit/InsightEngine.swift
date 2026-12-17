import Foundation

public enum InsightEngine {
    public static func insights(forMonth month: Date, now: Date = .now,
                                transactions: [TransactionSnapshot],
                                categories: [CategorySnapshot],
                                calendar: Calendar = .current) -> [Insight] {
        let budgets = budget(month: month, transactions: transactions, categories: categories, calendar: calendar)
        var result: [Insight] = []
        result += budgets.filter { $0.severity == .warning }                                   // presupuesto superado
        result += totalComparison(month: month, transactions: transactions, calendar: calendar)
        result += projection(month: month, now: now, transactions: transactions, calendar: calendar)
        result += categoryComparison(month: month, transactions: transactions, categories: categories, calendar: calendar)
        result += budgets.filter { $0.severity == .info }                                      // presupuesto poco margen
        return Array(result.prefix(4))
    }

    private static let esES = Locale(identifier: "es_ES")

    private static func euros(_ value: Decimal) -> String {
        MoneyFormat.string(value, minFractionDigits: 0, maxFractionDigits: 2, locale: esES)
    }

    private static func budget(month: Date, transactions: [TransactionSnapshot],
                               categories: [CategorySnapshot], calendar: Calendar) -> [Insight] {
        let spent = expensesByCategory(month: month, transactions: transactions, calendar: calendar)
        let limits = Dictionary(categories.compactMap { c in c.monthlyLimit.map { (c.id, $0) } },
                                uniquingKeysWith: { a, _ in a })
        let names = Dictionary(categories.map { ($0.id, $0.name) }, uniquingKeysWith: { a, _ in a })
        let progresses = BudgetCalculator.progresses(spentByCategory: spent, limits: limits)
            .sorted { a, b in a.fraction != b.fraction ? a.fraction > b.fraction : a.categoryID.uuidString < b.categoryID.uuidString }
        var over: [Insight] = []
        var near: [Insight] = []
        for p in progresses {
            guard let name = names[p.categoryID] else { continue }
            switch p.state {
            case .over:
                over.append(Insight(id: "budget-\(p.categoryID)", kind: .budget, severity: .warning,
                                    text: "\(name) superó su tope de \(euros(p.limit))."))
            case .warning:
                near.append(Insight(id: "budget-\(p.categoryID)", kind: .budget, severity: .info,
                                    text: "A \(name) le queda poco margen: \(euros(p.remaining))."))
            case .ok:
                continue
            }
        }
        return Array((over + near).prefix(2))
    }

    private static func projection(month: Date, now: Date, transactions: [TransactionSnapshot],
                                   calendar: Calendar) -> [Insight] {
        guard calendar.isDate(now, equalTo: month, toGranularity: .month) else { return [] }
        let daysElapsed = calendar.component(.day, from: now)
        guard daysElapsed >= 3 else { return [] }
        // Solo lo gastado HASTA now: un gasto con fecha futura del mes no debe inflar el ritmo.
        let accumulated = transactions
            .filter { $0.type == .expense && $0.date <= now
                      && calendar.isDate($0.date, equalTo: month, toGranularity: .month) }
            .reduce(Decimal(0)) { $0 + $1.amount }
        guard accumulated > 0, let range = calendar.range(of: .day, in: .month, for: month) else { return [] }
        let acc = (accumulated as NSDecimalNumber).doubleValue
        let projected = acc / Double(daysElapsed) * Double(range.count)
        let rounded = Int((projected / 10).rounded() * 10)
        return [Insight(id: "projection", kind: .projection, severity: .info,
                        text: "A este ritmo cerrarás el mes en unos \(euros(Decimal(rounded))).")]
    }

    private static func expensesByCategory(month: Date, transactions: [TransactionSnapshot],
                                           calendar: Calendar) -> [UUID: Decimal] {
        let monthTxns = transactions.filter { calendar.isDate($0.date, equalTo: month, toGranularity: .month) }
        return FinanceCalculator.totalExpensesByCategory(monthTxns)
    }

    private static func categoryComparison(month: Date, transactions: [TransactionSnapshot],
                                           categories: [CategorySnapshot], calendar: Calendar) -> [Insight] {
        let prevMonth = calendar.date(byAdding: .month, value: -1, to: month) ?? month
        let cur = expensesByCategory(month: month, transactions: transactions, calendar: calendar)
        let prev = expensesByCategory(month: prevMonth, transactions: transactions, calendar: calendar)
        let names = Dictionary(categories.map { ($0.id, $0.name) }, uniquingKeysWith: { a, _ in a })

        var best: (id: UUID, rel: Double, absDiff: Double)?
        for (id, curAmt) in cur {
            guard let prevAmt = prev[id], prevAmt > 0 else { continue }
            let diff = (curAmt - prevAmt) as NSDecimalNumber
            let absDiff = abs(diff.doubleValue)
            let rel = diff.doubleValue / (prevAmt as NSDecimalNumber).doubleValue
            guard abs(rel) >= 0.20, absDiff >= 10 else { continue }
            if best == nil || abs(rel) > abs(best!.rel)
                || (abs(rel) == abs(best!.rel) && absDiff > best!.absDiff)
                || (abs(rel) == abs(best!.rel) && absDiff == best!.absDiff && id.uuidString < best!.id.uuidString) {
                best = (id, rel, absDiff)
            }
        }
        guard let b = best, let name = names[b.id] else { return [] }
        let pct = Int((abs(b.rel) * 100).rounded())
        let severity: InsightSeverity = b.rel < 0 ? .positive : .info
        let word = b.rel < 0 ? "menos" : "más"
        return [Insight(id: "category-\(b.id)", kind: .categoryComparison, severity: severity,
                        text: "En \(name) gastaste un \(pct)% \(word) que el mes pasado.")]
    }

    private static func totalComparison(month: Date, transactions: [TransactionSnapshot],
                                        calendar: Calendar) -> [Insight] {
        let current = SummaryCalculator.summary(forMonth: month, transactions: transactions, calendar: calendar).totalExpense
        guard current > 0 else { return [] }
        let prevMonth = calendar.date(byAdding: .month, value: -1, to: month) ?? month
        let previous = SummaryCalculator.summary(forMonth: prevMonth, transactions: transactions, calendar: calendar).totalExpense
        guard let change = SummaryCalculator.expenseChangePercent(current: current, previous: previous) else { return [] }
        let pct = Int((abs(change) * 100).rounded())
        let text: String
        let severity: InsightSeverity
        if pct < 1 {
            text = "Este mes gastaste prácticamente lo mismo que el mes anterior."
            severity = .info
        } else if change < 0 {
            text = "Este mes gastaste un \(pct)% menos que el mes anterior."
            severity = .positive
        } else {
            text = "Este mes gastaste un \(pct)% más que el mes anterior."
            severity = .info
        }
        return [Insight(id: "total", kind: .totalComparison, severity: severity, text: text)]
    }
}
