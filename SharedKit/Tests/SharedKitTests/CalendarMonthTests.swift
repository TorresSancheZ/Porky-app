import XCTest
@testable import SharedKit

final class CalendarMonthTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }
    private func date(_ y: Int, _ m: Int, _ d: Int) -> Date {
        cal.date(from: DateComponents(year: y, month: m, day: d))!
    }
    private func snap(_ amount: Decimal, _ type: TransactionType, _ d: Date) -> TransactionSnapshot {
        TransactionSnapshot(amount: amount, type: type, categoryID: nil, date: d)
    }

    func test_activity_sumaIngresoYGastoPorDia() {
        let txns = [
            snap(10, .expense, date(2026, 6, 4)),
            snap(5,  .expense, date(2026, 6, 4)),
            snap(100, .income, date(2026, 6, 6)),
            snap(20, .expense, date(2026, 6, 6)),
        ]
        let act = CalendarMonth.activity(forMonth: date(2026, 6, 1), transactions: txns, calendar: cal)
        XCTAssertEqual(act.count, 2)
        XCTAssertEqual(act[0].day, date(2026, 6, 4))
        XCTAssertEqual(act[0].expense, 15)
        XCTAssertEqual(act[0].income, 0)
        XCTAssertFalse(act[0].hasIncome)
        XCTAssertTrue(act[0].hasExpense)
        XCTAssertEqual(act[1].day, date(2026, 6, 6))
        XCTAssertEqual(act[1].income, 100)
        XCTAssertEqual(act[1].expense, 20)
        XCTAssertTrue(act[1].hasIncome)
        XCTAssertTrue(act[1].hasExpense)
    }

    func test_activity_excluyeOtrosMesesYDiasSinActividad() {
        let txns = [
            snap(10, .expense, date(2026, 6, 15)),
            snap(99, .expense, date(2026, 5, 31)),   // mes anterior
            snap(99, .expense, date(2026, 7, 1)),    // mes siguiente
        ]
        let act = CalendarMonth.activity(forMonth: date(2026, 6, 10), transactions: txns, calendar: cal)
        XCTAssertEqual(act.map(\.day), [date(2026, 6, 15)])
    }

    func test_defaultSelectedDay_hoyDentroDelMes_devuelveHoy() {
        let act = [DayActivity(day: date(2026, 6, 5), income: 0, expense: 10)]
        let sel = CalendarMonth.defaultSelectedDay(forMonth: date(2026, 6, 1),
                                                   today: date(2026, 6, 20), activity: act, calendar: cal)
        XCTAssertEqual(sel, date(2026, 6, 20))
    }

    func test_defaultSelectedDay_hoyFueraDelMes_devuelveDiaConActividadMasReciente() {
        let act = [
            DayActivity(day: date(2026, 6, 5), income: 0, expense: 10),
            DayActivity(day: date(2026, 6, 22), income: 0, expense: 10),
        ]
        let sel = CalendarMonth.defaultSelectedDay(forMonth: date(2026, 6, 1),
                                                   today: date(2026, 9, 1), activity: act, calendar: cal)
        XCTAssertEqual(sel, date(2026, 6, 22))
    }

    func test_defaultSelectedDay_mesSinActividadYHoyFuera_devuelveNil() {
        let sel = CalendarMonth.defaultSelectedDay(forMonth: date(2026, 6, 1),
                                                   today: date(2026, 9, 1), activity: [], calendar: cal)
        XCTAssertNil(sel)
    }
}
