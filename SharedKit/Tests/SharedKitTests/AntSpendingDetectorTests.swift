import Testing
import Foundation
@testable import SharedKit

private func c() -> Calendar {
    var cal = Calendar(identifier: .gregorian); cal.timeZone = TimeZone(identifier: "Europe/Madrid")!; return cal
}
private func on(_ d: Int) -> Date { c().date(from: DateComponents(year: 2026, month: 3, day: d))! }
private func exp(_ amount: Decimal, cat: UUID?, day: Int, type: TransactionType = .expense) -> TransactionSnapshot {
    TransactionSnapshot(amount: amount, type: type, categoryID: cat, date: on(day))
}

@Test func hormigaCategoriaCumple() {
    let cafe = UUID()
    let txns = (1...6).map { exp(4, cat: cafe, day: $0) }   // 6 × 4 = 24
    let r = AntSpendingDetector.detect(forMonth: on(15), transactions: txns, calendar: c())
    #expect(r == [AntSpending(categoryID: cafe, count: 6, total: 24)])
}

@Test func hormigaNoLlegaAlCount() {
    let cafe = UUID()
    let txns = (1...4).map { exp(5, cat: cafe, day: $0) }   // count 4 < 5
    #expect(AntSpendingDetector.detect(forMonth: on(15), transactions: txns, calendar: c()).isEmpty)
}

@Test func hormigaNoLlegaALaSuma() {
    let cafe = UUID()
    let txns = (1...5).map { exp(3, cat: cafe, day: $0) }   // 5 × 3 = 15 < 20
    #expect(AntSpendingDetector.detect(forMonth: on(15), transactions: txns, calendar: c()).isEmpty)
}

@Test func hormigaIgnoraGastosGrandes() {
    let cafe = UUID()
    var txns = (1...5).map { exp(4, cat: cafe, day: $0) }   // 5 × 4 = 20 (cumple)
    txns.append(exp(50, cat: cafe, day: 6))                 // grande (>10): no cuenta
    let r = AntSpendingDetector.detect(forMonth: on(15), transactions: txns, calendar: c())
    #expect(r == [AntSpending(categoryID: cafe, count: 5, total: 20)])
}

@Test func hormigaIgnoraSinCategoriaEIngresos() {
    let cafe = UUID()
    var txns = (1...6).map { exp(4, cat: cafe, day: $0) }
    txns.append(exp(4, cat: nil, day: 7))                    // sin categoría
    txns.append(exp(4, cat: cafe, day: 8, type: .income))   // ingreso
    let r = AntSpendingDetector.detect(forMonth: on(15), transactions: txns, calendar: c())
    #expect(r == [AntSpending(categoryID: cafe, count: 6, total: 24)])
}

@Test func hormigaOrdenYTop3() {
    let a = UUID(); let b = UUID(); let d = UUID(); let e = UUID()
    var txns: [TransactionSnapshot] = []
    txns += (1...6).map { exp(5, cat: a, day: $0) }   // total 30
    txns += (1...6).map { exp(8, cat: b, day: $0) }   // total 48
    txns += (1...6).map { exp(6, cat: d, day: $0) }   // total 36
    txns += (1...6).map { exp(4, cat: e, day: $0) }   // total 24
    let r = AntSpendingDetector.detect(forMonth: on(15), transactions: txns, calendar: c())
    #expect(r.map(\.categoryID) == [b, d, a])          // top 3 por total: 48, 36, 30 (e=24 se corta)
    #expect(r.count == 3)
}

@Test func hormigaMesVacio() {
    #expect(AntSpendingDetector.detect(forMonth: on(15), transactions: [], calendar: c()).isEmpty)
}
