import Testing
import Foundation
@testable import SharedKit

private func madridCal() -> Calendar {
    var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "Europe/Madrid")!; return c
}
private func d(_ y: Int, _ m: Int, _ day: Int) -> Date {
    madridCal().date(from: DateComponents(year: y, month: m, day: day))!
}

@Test func insightTotalMenos() {
    let cal = madridCal()
    let txns = [
        TransactionSnapshot(amount: 100, type: .expense, date: d(2026, 2, 10)),
        TransactionSnapshot(amount: 85, type: .expense, date: d(2026, 3, 10)),
    ]
    let insights = InsightEngine.insights(forMonth: d(2026, 3, 15), now: d(2026, 4, 1),
                                          transactions: txns, categories: [], calendar: cal)
    #expect(insights == [Insight(id: "total", kind: .totalComparison, severity: .positive,
                                 text: "Este mes gastaste un 15% menos que el mes anterior.")])
}

@Test func insightTotalMas() {
    let cal = madridCal()
    let txns = [
        TransactionSnapshot(amount: 100, type: .expense, date: d(2026, 2, 10)),
        TransactionSnapshot(amount: 130, type: .expense, date: d(2026, 3, 10)),
    ]
    let insights = InsightEngine.insights(forMonth: d(2026, 3, 15), now: d(2026, 4, 1),
                                          transactions: txns, categories: [], calendar: cal)
    #expect(insights.first?.text == "Este mes gastaste un 30% más que el mes anterior.")
    #expect(insights.first?.severity == .info)
}

@Test func insightTotalSinMesPrevioSeOmite() {
    let cal = madridCal()
    let txns = [TransactionSnapshot(amount: 130, type: .expense, date: d(2026, 3, 10))]
    let insights = InsightEngine.insights(forMonth: d(2026, 3, 15), now: d(2026, 4, 1),
                                          transactions: txns, categories: [], calendar: cal)
    #expect(!insights.contains { $0.kind == .totalComparison })
}

@Test func insightTotalMesVacioSeOmite() {
    let cal = madridCal()
    // Mes anterior con gasto, mes en curso vacío → no debe emitir comparativa total.
    let txns = [TransactionSnapshot(amount: 100, type: .expense, date: d(2026, 2, 10))]
    let insights = InsightEngine.insights(forMonth: d(2026, 3, 15), now: d(2026, 4, 1),
                                          transactions: txns, categories: [], calendar: cal)
    #expect(!insights.contains { $0.kind == .totalComparison })
}

@Test func insightCategoriaMas() {
    let cal = madridCal()
    let rest = UUID()
    let txns = [
        TransactionSnapshot(amount: 100, type: .expense, categoryID: rest, date: d(2026, 2, 10)),
        TransactionSnapshot(amount: 130, type: .expense, categoryID: rest, date: d(2026, 3, 10)),
    ]
    let cats = [CategorySnapshot(id: rest, name: "Restaurantes")]
    let insights = InsightEngine.insights(forMonth: d(2026, 3, 15), now: d(2026, 4, 1),
                                          transactions: txns, categories: cats, calendar: cal)
    #expect(insights.contains { $0.kind == .categoryComparison
        && $0.text == "En Restaurantes gastaste un 30% más que el mes pasado." })
}

@Test func insightProyeccion() {
    let cal = madridCal()
    let txns = [TransactionSnapshot(amount: 300, type: .expense, date: d(2026, 3, 5))]
    // now = 10 de marzo → 300 / 10 días × 31 = 930
    let insights = InsightEngine.insights(forMonth: d(2026, 3, 1), now: d(2026, 3, 10),
                                          transactions: txns, categories: [], calendar: cal)
    #expect(insights.contains { $0.kind == .projection
        && $0.text == "A este ritmo cerrarás el mes en unos 930 €." })
}

@Test func insightProyeccionSoloMesActual() {
    let cal = madridCal()
    let txns = [TransactionSnapshot(amount: 300, type: .expense, date: d(2026, 3, 5))]
    // now en abril → marzo no es el mes en curso → sin proyección
    let insights = InsightEngine.insights(forMonth: d(2026, 3, 1), now: d(2026, 4, 10),
                                          transactions: txns, categories: [], calendar: cal)
    #expect(!insights.contains { $0.kind == .projection })
}

@Test func insightPresupuestoSuperado() {
    let cal = madridCal()
    let ocio = UUID()
    let txns = [TransactionSnapshot(amount: 120, type: .expense, categoryID: ocio, date: d(2026, 3, 10))]
    let cats = [CategorySnapshot(id: ocio, name: "Ocio", monthlyLimit: 100)]
    let insights = InsightEngine.insights(forMonth: d(2026, 3, 15), now: d(2026, 4, 1),
                                          transactions: txns, categories: cats, calendar: cal)
    #expect(insights.contains { $0.kind == .budget && $0.severity == .warning
        && $0.text == "Ocio superó su tope de 100 €." })
}

@Test func insightPresupuestoPocoMargen() {
    let cal = madridCal()
    let comida = UUID()
    let txns = [TransactionSnapshot(amount: 85, type: .expense, categoryID: comida, date: d(2026, 3, 10))]
    let cats = [CategorySnapshot(id: comida, name: "Comida", monthlyLimit: 100)]
    let insights = InsightEngine.insights(forMonth: d(2026, 3, 15), now: d(2026, 4, 1),
                                          transactions: txns, categories: cats, calendar: cal)
    #expect(insights.contains { $0.kind == .budget && $0.severity == .info
        && $0.text == "A Comida le queda poco margen: 15 €." })
}

@Test func insightsOrdenYCorteA4() {
    let cal = madridCal()
    let ocio = UUID(); let comida = UUID(); let rest = UUID()
    let cats = [
        CategorySnapshot(id: ocio, name: "Ocio", monthlyLimit: 100),
        CategorySnapshot(id: comida, name: "Comida", monthlyLimit: 100),
        CategorySnapshot(id: rest, name: "Restaurantes"),
    ]
    let txns = [
        TransactionSnapshot(amount: 100, type: .expense, categoryID: ocio, date: d(2026, 2, 10)),
        TransactionSnapshot(amount: 90, type: .expense, categoryID: comida, date: d(2026, 2, 10)),
        TransactionSnapshot(amount: 50, type: .expense, categoryID: rest, date: d(2026, 2, 10)),
        TransactionSnapshot(amount: 120, type: .expense, categoryID: ocio, date: d(2026, 3, 10)),
        TransactionSnapshot(amount: 85, type: .expense, categoryID: comida, date: d(2026, 3, 10)),
        TransactionSnapshot(amount: 80, type: .expense, categoryID: rest, date: d(2026, 3, 10)),
    ]
    // 5 candidatos (Ocio superado, total, proyección, Restaurantes, Comida poco margen) → corta a 4
    let insights = InsightEngine.insights(forMonth: d(2026, 3, 1), now: d(2026, 3, 20),
                                          transactions: txns, categories: cats, calendar: cal)
    #expect(insights.count == 4)
    #expect(insights.map(\.kind) == [.budget, .totalComparison, .projection, .categoryComparison])
    #expect(insights[0].text == "Ocio superó su tope de 100 €.")
    #expect(!insights.contains { $0.text.contains("Comida") })
}

@Test func insightCategoriaBajoUmbralNoAparece() {
    let cal = madridCal()
    let rest = UUID()
    let txns = [
        TransactionSnapshot(amount: 100, type: .expense, categoryID: rest, date: d(2026, 2, 10)),
        TransactionSnapshot(amount: 110, type: .expense, categoryID: rest, date: d(2026, 3, 10)),
    ]
    let cats = [CategorySnapshot(id: rest, name: "Restaurantes")]
    let insights = InsightEngine.insights(forMonth: d(2026, 3, 15), now: d(2026, 4, 1),
                                          transactions: txns, categories: cats, calendar: cal)
    #expect(!insights.contains { $0.kind == .categoryComparison })
}

@Test func insightTotalPracticamenteLoMismo() {
    let cal = madridCal()
    let txns = [
        TransactionSnapshot(amount: 100, type: .expense, date: d(2026, 2, 10)),
        TransactionSnapshot(amount: 100, type: .expense, date: d(2026, 3, 10)),
    ]
    let insights = InsightEngine.insights(forMonth: d(2026, 3, 15), now: d(2026, 4, 1),
                                          transactions: txns, categories: [], calendar: cal)
    #expect(insights == [Insight(id: "total", kind: .totalComparison, severity: .info,
                                 text: "Este mes gastaste prácticamente lo mismo que el mes anterior.")])
}

@Test func insightCategoriaMenos() {
    let cal = madridCal()
    let rest = UUID()
    let txns = [
        TransactionSnapshot(amount: 100, type: .expense, categoryID: rest, date: d(2026, 2, 10)),
        TransactionSnapshot(amount: 70, type: .expense, categoryID: rest, date: d(2026, 3, 10)),
    ]
    let cats = [CategorySnapshot(id: rest, name: "Restaurantes")]
    let insights = InsightEngine.insights(forMonth: d(2026, 3, 15), now: d(2026, 4, 1),
                                          transactions: txns, categories: cats, calendar: cal)
    #expect(insights.contains { $0.kind == .categoryComparison && $0.severity == .positive
        && $0.text == "En Restaurantes gastaste un 30% menos que el mes pasado." })
}

@Test func insightProyeccionRedondeaADecena() {
    let cal = madridCal()
    // día 7, acumulado 100 → 100/7×31 = 442.857 → redondeo a decena = 440
    let txns = [TransactionSnapshot(amount: 100, type: .expense, date: d(2026, 3, 3))]
    let insights = InsightEngine.insights(forMonth: d(2026, 3, 1), now: d(2026, 3, 7),
                                          transactions: txns, categories: [], calendar: cal)
    #expect(insights.contains { $0.kind == .projection
        && $0.text == "A este ritmo cerrarás el mes en unos 440 €." })
}

@Test func insightProyeccionMenosDeTresDias() {
    let cal = madridCal()
    let txns = [TransactionSnapshot(amount: 100, type: .expense, date: d(2026, 3, 1))]
    // día 2 (< 3) → sin proyección
    let insights = InsightEngine.insights(forMonth: d(2026, 3, 1), now: d(2026, 3, 2),
                                          transactions: txns, categories: [], calendar: cal)
    #expect(!insights.contains { $0.kind == .projection })
}

@Test func insightProyeccionIgnoraGastosFuturos() {
    let cal = madridCal()
    // día 10; gasto día 5 = 100 (cuenta), gasto día 20 = 500 (futuro → se ignora)
    let txns = [
        TransactionSnapshot(amount: 100, type: .expense, date: d(2026, 3, 5)),
        TransactionSnapshot(amount: 500, type: .expense, date: d(2026, 3, 20)),
    ]
    let insights = InsightEngine.insights(forMonth: d(2026, 3, 1), now: d(2026, 3, 10),
                                          transactions: txns, categories: [], calendar: cal)
    // 100/10×31 = 310 (no 600/10×31)
    #expect(insights.contains { $0.kind == .projection
        && $0.text == "A este ritmo cerrarás el mes en unos 310 €." })
}
