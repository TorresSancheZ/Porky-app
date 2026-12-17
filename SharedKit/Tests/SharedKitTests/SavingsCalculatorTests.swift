import Testing
import Foundation
@testable import SharedKit

@Test func savedAmountSumaConSigno() {
    #expect(SavingsCalculator.savedAmount([100, 50, 25]) == 175)
}

@Test func savedAmountConRetiradasResta() {
    #expect(SavingsCalculator.savedAmount([100, -30, 50]) == 120)
}

@Test func savedAmountVacioEsCero() {
    #expect(SavingsCalculator.savedAmount([]) == 0)
}

@Test func progressEsRatioLimitado() {
    #expect(abs(SavingsCalculator.progress(target: 2000, saved: 1300) - 0.65) < 1e-10)
}

@Test func progressSeLimitaAUno() {
    #expect(SavingsCalculator.progress(target: 100, saved: 160) == 1.0)
}

@Test func progressNoEsNegativo() {
    #expect(SavingsCalculator.progress(target: 100, saved: -50) == 0.0)
}

@Test func progressConMetaCeroEsCero() {
    #expect(SavingsCalculator.progress(target: 0, saved: 50) == 0.0)
}

@Test func remainingEsLoQueFalta() {
    #expect(SavingsCalculator.remaining(target: 1000, saved: 300) == 700)
}

@Test func remainingNuncaNegativo() {
    #expect(SavingsCalculator.remaining(target: 1000, saved: 1200) == 0)
}

@Test func isReachedEnLaMeta() {
    #expect(SavingsCalculator.isReached(target: 1000, saved: 1000) == true)
    #expect(SavingsCalculator.isReached(target: 1000, saved: 1500) == true)
    #expect(SavingsCalculator.isReached(target: 1000, saved: 999) == false)
}

@Test func isReachedConMetaCeroEsFalse() {
    #expect(SavingsCalculator.isReached(target: 0, saved: 50) == false)
}

private func fecha(_ y: Int, _ m: Int, _ d: Int) -> Date {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    return cal.date(from: DateComponents(year: y, month: m, day: d))!
}

private var calUTC: Calendar {
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = TimeZone(identifier: "UTC")!
    return cal
}

@Test func monthlyAmountNeededRepartePorMeses() {
    let now = fecha(2026, 1, 1)
    let deadline = fecha(2026, 5, 1) // 4 meses
    let r = SavingsCalculator.monthlyAmountNeeded(remaining: 800, deadline: deadline, from: now, calendar: calUTC)
    #expect(r == 200)
}

@Test func monthlyAmountNeededPlazoVencidoEsNil() {
    let now = fecha(2026, 6, 1)
    let deadline = fecha(2026, 5, 1)
    #expect(SavingsCalculator.monthlyAmountNeeded(remaining: 800, deadline: deadline, from: now, calendar: calUTC) == nil)
}

@Test func monthlyAmountNeededYaConseguidaEsNil() {
    let now = fecha(2026, 1, 1)
    let deadline = fecha(2026, 5, 1)
    #expect(SavingsCalculator.monthlyAmountNeeded(remaining: 0, deadline: deadline, from: now, calendar: calUTC) == nil)
}

@Test func monthlyAmountNeededUltimoMesUsaMinimoUno() {
    let now = fecha(2026, 1, 1)
    let deadline = fecha(2026, 1, 20) // 0 meses completos → divisor 1
    let r = SavingsCalculator.monthlyAmountNeeded(remaining: 300, deadline: deadline, from: now, calendar: calUTC)
    #expect(r == 300)
}

@Test func estimatedCompletionSinHistorialEsNil() {
    let now = fecha(2026, 3, 1)
    #expect(SavingsCalculator.estimatedCompletionDate(remaining: 500, contributions: [], now: now, calendar: calUTC) == nil)
}

@Test func estimatedCompletionRitmoNoPositivoEsNil() {
    let now = fecha(2026, 3, 1)
    let contribs = [(date: fecha(2026, 1, 1), amount: Decimal(100)), (date: fecha(2026, 2, 1), amount: Decimal(-100))]
    #expect(SavingsCalculator.estimatedCompletionDate(remaining: 500, contributions: contribs, now: now, calendar: calUTC) == nil)
}

@Test func estimatedCompletionConRitmoDaFechaFutura() {
    // 100 € en 50 días => 2 €/día. Faltan 100 € => 50 días desde now.
    let now = fecha(2026, 2, 20)
    let contribs = [(date: fecha(2026, 1, 1), amount: Decimal(100))]
    let estimada = SavingsCalculator.estimatedCompletionDate(remaining: 100, contributions: contribs, now: now, calendar: calUTC)
    #expect(estimada == fecha(2026, 4, 11)) // 20 feb + 50 días
}
