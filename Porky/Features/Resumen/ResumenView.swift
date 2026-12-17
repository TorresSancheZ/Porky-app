import SwiftUI
import SwiftData
import SharedKit

struct ResumenView: View {
    @State private var month: Date = Calendar.current.startOfMonth(for: .now)

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                HomeHeader()
                HomeMonthNavigator(month: $month)
                MonthSummaryView(month: month)
            }
            .padding(.horizontal, 20)
            .padding(.top, 78)
            .padding(.bottom, 112)
        }
        .scrollIndicators(.hidden)
    }
}

private struct MonthSummaryView: View {
    @Environment(AppState.self) private var appState
    let month: Date

    @Query private var transactions: [SharedKit.Transaction]
    @Query(sort: \SharedKit.Category.name) private var categories: [SharedKit.Category]
    @Query(sort: \SharedKit.SavingsGoal.name) private var goals: [SharedKit.SavingsGoal]

    init(month: Date) {
        self.month = month
        let cal = Calendar.current
        let startCurrent = cal.dateInterval(of: .month, for: month)?.start ?? month
        let start = cal.date(byAdding: .month, value: -5, to: startCurrent) ?? startCurrent
        let end = cal.date(byAdding: .month, value: 1, to: startCurrent) ?? startCurrent
        _transactions = Query(
            filter: #Predicate<SharedKit.Transaction> { $0.date >= start && $0.date < end },
            sort: \SharedKit.Transaction.date
        )
    }

    private var snapshots: [TransactionSnapshot] { transactions.map(\.snapshot) }
    private var summary: MonthlySummary {
        SummaryCalculator.summary(forMonth: month, transactions: snapshots)
    }
    private var previousSummary: MonthlySummary {
        let prev = Calendar.current.date(byAdding: .month, value: -1, to: month) ?? month
        return SummaryCalculator.summary(forMonth: prev, transactions: snapshots)
    }
    private var categoriesByID: [UUID: SharedKit.Category] {
        Dictionary(categories.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    }
    private var expenseChange: Double? {
        SummaryCalculator.expenseChangePercent(current: summary.totalExpense,
                                                previous: previousSummary.totalExpense)
    }
    private var slices: [CategorySlice] {
        summary.expenseByCategory
            .compactMap { id, amount -> CategorySlice? in
                guard let category = categoriesByID[id] else { return nil }
                return CategorySlice(category: category, amount: amount,
                                     percent: summary.expensePercent(of: id))
            }
            .sorted { $0.amount > $1.amount }
    }
    private var limitsByCategory: [UUID: Decimal] {
        var result: [UUID: Decimal] = [:]
        for category in categories {
            if let limit = category.monthlyLimit, limit > 0 { result[category.id] = limit }
        }
        return result
    }
    private var budgetProgresses: [BudgetProgress] {
        BudgetCalculator.progresses(spentByCategory: summary.expenseByCategory,
                                    limits: limitsByCategory)
            .sorted { $0.fraction > $1.fraction }
    }
    private var series: [Decimal] {
        SummaryCalculator.monthlyBalanceSeries(endingAt: month, count: 6, transactions: snapshots)
    }
    private var categorySnapshots: [CategorySnapshot] {
        categories.map { CategorySnapshot(id: $0.id, name: $0.name, monthlyLimit: $0.monthlyLimit) }
    }
    private var insights: [Insight] {
        InsightEngine.insights(forMonth: month, transactions: snapshots, categories: categorySnapshots)
    }
    private var antSpending: [AntSpending] {
        AntSpendingDetector.detect(forMonth: month, transactions: snapshots)
    }

    var body: some View {
        let summary = self.summary
        VStack(spacing: 14) {
            BalanceHeroCard(balance: summary.balance, changePercent: expenseChange, series: series)
            IncomeExpenseRow(income: summary.totalIncome, expense: summary.totalExpense)
            if !insights.isEmpty {
                InsightsSection(insights: insights)
            }
            if !antSpending.isEmpty {
                AntSpendingSection(items: antSpending, categoriesByID: categoriesByID)
            }
            CategoryDonutChart(slices: slices, total: summary.totalExpense) { categoryID in
                appState.showMovimientos(filteringCategory: categoryID)
            }
            BudgetSection(progresses: budgetProgresses, categoriesByID: categoriesByID) { categoryID in
                appState.showMovimientos(filteringCategory: categoryID)
            }
            HuchasPreview(goals: goals)
        }
    }
}
