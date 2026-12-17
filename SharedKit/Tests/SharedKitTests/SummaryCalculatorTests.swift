import Testing
import Foundation
@testable import SharedKit

private func utcCalendar() -> Calendar {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    return cal
}

private func date(_ y: Int, _ m: Int, _ d: Int) -> Date {
    var c = DateComponents(); c.year = y; c.month = m; c.day = d; c.hour = 12
    return utcCalendar().date(from: c)!
}

@Test func summaryCalculaTotalesYBalanceDelMes() {
    let comida = UUID()
    let txns = [
        TransactionSnapshot(amount: 1000, type: .income, date: date(2026, 6, 1)),
        TransactionSnapshot(amount: 200, type: .expense, categoryID: comida, date: date(2026, 6, 5)),
        TransactionSnapshot(amount: 50, type: .expense, categoryID: comida, date: date(2026, 6, 5)),
        // otro mes: debe excluirse
        TransactionSnapshot(amount: 999, type: .expense, categoryID: comida, date: date(2026, 5, 20)),
    ]
    let s = SummaryCalculator.summary(forMonth: date(2026, 6, 15), transactions: txns, calendar: utcCalendar())

    #expect(s.totalIncome == 1000)
    #expect(s.totalExpense == 250)
    #expect(s.balance == 750)
    #expect(s.expenseByCategory[comida] == 250)
}

@Test func summaryAgrupaGastoPorDia() {
    let txns = [
        TransactionSnapshot(amount: 30, type: .expense, date: date(2026, 6, 5)),
        TransactionSnapshot(amount: 10, type: .expense, date: date(2026, 6, 5)),
        TransactionSnapshot(amount: 20, type: .expense, date: date(2026, 6, 7)),
    ]
    let s = SummaryCalculator.summary(forMonth: date(2026, 6, 1), transactions: txns, calendar: utcCalendar())

    #expect(s.dailyExpense.count == 2)
    #expect(s.dailyExpense.first?.day == date(2026, 6, 5).addingTimeInterval(-12 * 3600)) // startOfDay
    #expect(s.dailyExpense.first?.expense == 40)
    #expect(s.dailyExpense.last?.expense == 20)
}

@Test func expensePercentEsLaProporcion() {
    let comida = UUID()
    let txns = [
        TransactionSnapshot(amount: 75, type: .expense, categoryID: comida, date: date(2026, 6, 5)),
        TransactionSnapshot(amount: 25, type: .expense, categoryID: UUID(), date: date(2026, 6, 6)),
    ]
    let s = SummaryCalculator.summary(forMonth: date(2026, 6, 1), transactions: txns, calendar: utcCalendar())
    #expect(abs(s.expensePercent(of: comida) - 0.75) < 1e-10)
}

@Test func expenseChangePercentPositivoYNegativo() {
    #expect(abs(SummaryCalculator.expenseChangePercent(current: 120, previous: 100)! - 0.20) < 1e-10)
    #expect(abs(SummaryCalculator.expenseChangePercent(current: 85, previous: 100)! - (-0.15)) < 1e-10)
}

@Test func expenseChangePercentEsNilSiElMesAnteriorEsCero() {
    #expect(SummaryCalculator.expenseChangePercent(current: 50, previous: 0) == nil)
}

@Test func testMonthlyBalanceSeriesOrderAndLength() {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "Europe/Madrid")!
    func d(_ y: Int, _ m: Int, _ day: Int) -> Date {
        cal.date(from: DateComponents(year: y, month: m, day: day))!
    }
    let txns = [
        TransactionSnapshot(amount: 100, type: .income, date: d(2026, 5, 10)),
        TransactionSnapshot(amount: 40, type: .expense, date: d(2026, 5, 12)),
        TransactionSnapshot(amount: 200, type: .income, date: d(2026, 7, 3)),
    ]
    let series = SummaryCalculator.monthlyBalanceSeries(
        endingAt: d(2026, 7, 15), count: 3, transactions: txns, calendar: cal)
    #expect(series.count == 3)
    #expect(series[0] == 60)   // mayo: 100 - 40
    #expect(series[1] == 0)    // junio: sin movimientos
    #expect(series[2] == 200)  // julio: 200
}

@Test func testMonthlyBalanceSeriesCountOne() {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "Europe/Madrid")!
    let d = cal.date(from: DateComponents(year: 2026, month: 7, day: 15))!
    let txns = [TransactionSnapshot(amount: 200, type: .income, date: d)]
    #expect(SummaryCalculator.monthlyBalanceSeries(endingAt: d, count: 1, transactions: txns, calendar: cal) == [200])
}

@Test func testMonthlyBalanceSeriesCountZeroIsEmpty() {
    #expect(SummaryCalculator.monthlyBalanceSeries(endingAt: Date.now, count: 0, transactions: []) == [])
}

@Test func testMonthlyBalanceSeriesCrossesYearBoundary() {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "Europe/Madrid")!
    func d(_ y: Int, _ m: Int, _ day: Int) -> Date { cal.date(from: DateComponents(year: y, month: m, day: day))! }
    let txns = [TransactionSnapshot(amount: 30, type: .expense, date: d(2025, 12, 5))]
    let series = SummaryCalculator.monthlyBalanceSeries(
        endingAt: d(2026, 1, 20), count: 3, transactions: txns, calendar: cal)
    #expect(series == [0, -30, 0])  // nov 2025, dic 2025 (-30), ene 2026
}
