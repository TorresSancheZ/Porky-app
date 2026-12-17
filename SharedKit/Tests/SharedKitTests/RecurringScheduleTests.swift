import Testing
import Foundation
@testable import SharedKit

private func cal() -> Calendar {
    var c = Calendar(identifier: .gregorian)
    c.timeZone = TimeZone(identifier: "Europe/Madrid")!
    return c
}
private func day(_ y: Int, _ m: Int, _ d: Int) -> Date {
    cal().date(from: DateComponents(year: y, month: m, day: d))!
}

@Test func mensualDia15GeneraCadaMes() {
    let occ = RecurringSchedule.dueOccurrences(
        startDate: day(2026, 1, 15), frequency: .monthly, endKind: .never, endDate: nil,
        maxOccurrences: nil, after: nil, upTo: day(2026, 3, 20), calendar: cal())
    #expect(occ == [day(2026, 1, 15), day(2026, 2, 15), day(2026, 3, 15)])
}

@Test func mensualDia31SeRecortaEnMesesCortos() {
    let occ = RecurringSchedule.dueOccurrences(
        startDate: day(2026, 1, 31), frequency: .monthly, endKind: .never, endDate: nil,
        maxOccurrences: nil, after: nil, upTo: day(2026, 4, 1), calendar: cal())
    // feb 2026 no bisiesto → 28; abril → 30 (pero abril es > upTo, no entra)
    #expect(occ == [day(2026, 1, 31), day(2026, 2, 28), day(2026, 3, 31)])
}

@Test func anualBisiesto29FebSeRecortaEnAnoNoBisiesto() {
    let occ = RecurringSchedule.dueOccurrences(
        startDate: day(2024, 2, 29), frequency: .yearly, endKind: .never, endDate: nil,
        maxOccurrences: nil, after: nil, upTo: day(2026, 3, 1), calendar: cal())
    #expect(occ == [day(2024, 2, 29), day(2025, 2, 28), day(2026, 2, 28)])
}

@Test func semanalCada7Dias() {
    let occ = RecurringSchedule.dueOccurrences(
        startDate: day(2026, 1, 5), frequency: .weekly, endKind: .never, endDate: nil,
        maxOccurrences: nil, after: nil, upTo: day(2026, 1, 20), calendar: cal())
    #expect(occ == [day(2026, 1, 5), day(2026, 1, 12), day(2026, 1, 19)])
}

@Test func cursorSaltaLasYaPreparadas() {
    let occ = RecurringSchedule.dueOccurrences(
        startDate: day(2026, 1, 15), frequency: .monthly, endKind: .never, endDate: nil,
        maxOccurrences: nil, after: day(2026, 1, 20), upTo: day(2026, 3, 20), calendar: cal())
    #expect(occ == [day(2026, 2, 15), day(2026, 3, 15)])
}

@Test func finPorFechaCorta() {
    let occ = RecurringSchedule.dueOccurrences(
        startDate: day(2026, 1, 15), frequency: .monthly, endKind: .untilDate, endDate: day(2026, 2, 20),
        maxOccurrences: nil, after: nil, upTo: day(2026, 6, 1), calendar: cal())
    #expect(occ == [day(2026, 1, 15), day(2026, 2, 15)])
}

@Test func finPorNVecesDaExactamenteN() {
    let occ = RecurringSchedule.dueOccurrences(
        startDate: day(2026, 1, 15), frequency: .monthly, endKind: .occurrences, endDate: nil,
        maxOccurrences: 2, after: nil, upTo: day(2026, 12, 1), calendar: cal())
    #expect(occ == [day(2026, 1, 15), day(2026, 2, 15)])
}

@Test func inicioEnFuturoNoGeneraNada() {
    let occ = RecurringSchedule.dueOccurrences(
        startDate: day(2026, 6, 15), frequency: .monthly, endKind: .never, endDate: nil,
        maxOccurrences: nil, after: nil, upTo: day(2026, 1, 20), calendar: cal())
    #expect(occ.isEmpty)
}

@Test func nextOccurrenceSiguienteFutura() {
    let next = RecurringSchedule.nextOccurrence(
        startDate: day(2026, 1, 15), frequency: .monthly, endKind: .never, endDate: nil,
        maxOccurrences: nil, after: day(2026, 2, 1), calendar: cal())
    #expect(next == day(2026, 2, 15))
}

@Test func nextOccurrenceNilSiTerminada() {
    let next = RecurringSchedule.nextOccurrence(
        startDate: day(2026, 1, 15), frequency: .monthly, endKind: .occurrences, endDate: nil,
        maxOccurrences: 1, after: day(2026, 2, 1), calendar: cal())
    #expect(next == nil)
}

@Test func upcomingDevuelveLasProximasN() {
    let occ = RecurringSchedule.upcomingOccurrences(
        startDate: day(2026, 1, 15), frequency: .monthly, endKind: .never, endDate: nil,
        maxOccurrences: nil, after: day(2026, 2, 1), count: 3, calendar: cal())
    #expect(occ == [day(2026, 2, 15), day(2026, 3, 15), day(2026, 4, 15)])
}

@Test func upcomingRespetaFinPorFecha() {
    let occ = RecurringSchedule.upcomingOccurrences(
        startDate: day(2026, 1, 15), frequency: .monthly, endKind: .untilDate, endDate: day(2026, 3, 20),
        maxOccurrences: nil, after: day(2026, 2, 1), count: 5, calendar: cal())
    #expect(occ == [day(2026, 2, 15), day(2026, 3, 15)])
}

@Test func upcomingRespetaFinPorN() {
    // maxOccurrences 3 → índices 0,1,2 (ene/feb/mar 15); after=feb1 salta el índice 0
    let occ = RecurringSchedule.upcomingOccurrences(
        startDate: day(2026, 1, 15), frequency: .monthly, endKind: .occurrences, endDate: nil,
        maxOccurrences: 3, after: day(2026, 2, 1), count: 5, calendar: cal())
    #expect(occ == [day(2026, 2, 15), day(2026, 3, 15)])
}

@Test func upcomingReglaTerminadaVacio() {
    let occ = RecurringSchedule.upcomingOccurrences(
        startDate: day(2026, 1, 15), frequency: .monthly, endKind: .occurrences, endDate: nil,
        maxOccurrences: 1, after: day(2026, 2, 1), count: 3, calendar: cal())
    #expect(occ.isEmpty)
}

@Test func upcomingCountCeroVacio() {
    #expect(RecurringSchedule.upcomingOccurrences(
        startDate: day(2026, 1, 15), frequency: .monthly, endKind: .never, endDate: nil,
        maxOccurrences: nil, after: day(2026, 1, 1), count: 0, calendar: cal()).isEmpty)
}

@Test func upcomingIncluyeOcurrenciaDeHoyConAfterJustoAntes() {
    let hoy = day(2026, 3, 5)
    let justoAntes = hoy.addingTimeInterval(-1)   // 2026-03-04 23:59:59
    let occ = RecurringSchedule.upcomingOccurrences(
        startDate: day(2026, 1, 5), frequency: .monthly, endKind: .never, endDate: nil,
        maxOccurrences: nil, after: justoAntes, count: 1, calendar: cal())
    #expect(occ == [hoy])
}
