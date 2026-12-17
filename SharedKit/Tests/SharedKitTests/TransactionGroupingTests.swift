import Testing
import Foundation
@testable import SharedKit

private func utcCalendar() -> Calendar {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    return cal
}

private func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12) -> Date {
    var c = DateComponents(); c.year = y; c.month = m; c.day = d; c.hour = h
    return utcCalendar().date(from: c)!
}

@Test func agrupaPorDiaYCalculaNetoYOrdenaDescendente() {
    let txns = [
        TransactionSnapshot(amount: 100, type: .income, date: date(2026, 6, 19, 9)),
        TransactionSnapshot(amount: 30, type: .expense, date: date(2026, 6, 19, 18)),
        TransactionSnapshot(amount: 50, type: .expense, date: date(2026, 6, 18, 10)),
    ]
    let groups = TransactionGrouping.byDay(txns, calendar: utcCalendar())

    #expect(groups.count == 2)
    // Orden descendente: el día 19 primero.
    #expect(groups[0].net == 70)   // +100 − 30
    #expect(groups[1].net == -50)
    // Dentro del día, orden descendente por hora: 18h antes que 9h.
    #expect(groups[0].items.first?.date == date(2026, 6, 19, 18))
}

@Test func agrupaListaVaciaDevuelveVacio() {
    let groups = TransactionGrouping.byDay([TransactionSnapshot](), calendar: utcCalendar())
    #expect(groups.isEmpty)
}
