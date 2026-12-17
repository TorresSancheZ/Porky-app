import Testing
import Foundation
@testable import SharedKit

private func madridCal() -> Calendar {
    var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "Europe/Madrid")!; return c
}

@Test func totalPorPalabraClave() {
    let lines = ["MERCADONA S.A.", "Leche 1,20", "Pan 0,80", "TOTAL 2,00"]
    #expect(ReceiptParser.parse(lines: lines).amount == Decimal(string: "2.00"))
}

@Test func totalIgnoraSubtotalYCogeTotalAPagar() {
    let lines = ["SUBTOTAL 10,00", "IVA 2,10", "TOTAL A PAGAR 12,10"]
    #expect(ReceiptParser.parse(lines: lines).amount == Decimal(string: "12.10"))
}

@Test func totalPorMayorImporteSinKeyword() {
    let lines = ["Cafe 1,50", "Tostada 2,30", "Gracias por su visita"]
    #expect(ReceiptParser.parse(lines: lines).amount == Decimal(string: "2.30"))
}

@Test func importeConMilesYComaDecimal() {
    #expect(ReceiptParser.parse(lines: ["TOTAL 1.234,56"]).amount == Decimal(string: "1234.56"))
}

@Test func importeConPuntoDecimal() {
    #expect(ReceiptParser.parse(lines: ["TOTAL 12.34"]).amount == Decimal(string: "12.34"))
}

@Test func fechaDdMmAaaa() {
    let cal = madridCal()
    let scan = ReceiptParser.parse(lines: ["MERCADONA", "Fecha: 05/03/2026", "TOTAL 2,00"], calendar: cal)
    #expect(cal.dateComponents([.year, .month, .day], from: scan.date!) == DateComponents(year: 2026, month: 3, day: 5))
}

@Test func fechaAnioDosDigitos() {
    let cal = madridCal()
    let scan = ReceiptParser.parse(lines: ["10-02-26"], calendar: cal)
    #expect(cal.dateComponents([.year, .month, .day], from: scan.date!) == DateComponents(year: 2026, month: 2, day: 10))
}

@Test func comercioPrimeraLineaSaltandoRuido() {
    let lines = ["FACTURA SIMPLIFICADA", "BAR PEPE", "Cafe 1,50", "TOTAL 1,50"]
    #expect(ReceiptParser.parse(lines: lines).merchant == "BAR PEPE")
}

@Test func ticketVacioTodoNil() {
    let scan = ReceiptParser.parse(lines: ["", "   ", "??"])
    #expect(scan.amount == nil)
    #expect(scan.date == nil)
    #expect(scan.merchant == nil)
}

@Test func fallbackIgnoraPorcentajeIVA() {
    let lines = ["Cafe 12,10", "IVA 21,00%"]
    #expect(ReceiptParser.parse(lines: lines).amount == Decimal(string: "12.10"))
}

@Test func comercioNoConfundeSubcadenasDeRuido() {
    let lines = ["HOTEL PEPE", "IVA 21,00%", "TOTAL 50,00"]
    #expect(ReceiptParser.parse(lines: lines).merchant == "HOTEL PEPE")
}

@Test func fallbackIgnoraLineasDePago() {
    let lines = ["Cafe 2,30", "ENTREGADO 50,00", "CAMBIO 47,70"]
    #expect(ReceiptParser.parse(lines: lines).amount == Decimal(string: "2.30"))
}

@Test func fallbackIgnoraDevolucionConAcento() {
    let lines = ["Cafe 2,30", "DEVOLUCIÓN 50,00"]
    #expect(ReceiptParser.parse(lines: lines).amount == Decimal(string: "2.30"))
}

@Test func totalEnteroSinDecimales() {
    #expect(ReceiptParser.parse(lines: ["TOTAL 25"]).amount == Decimal(25))
}

@Test func importeEnteroSinDecimales() {
    #expect(ReceiptParser.parse(lines: ["IMPORTE 8"]).amount == Decimal(8))
}

@Test func enteroConVariosNumerosNoSeCoge() {
    // Dos números en la línea keyword → ambiguo → no coge entero (queda nil).
    #expect(ReceiptParser.parse(lines: ["N TICKET 1234 TOTAL 25"]).amount == nil)
}

@Test func fechaImposibleSeDescarta() {
    let cal = madridCal()
    let scan = ReceiptParser.parse(lines: ["31/02/2026", "TOTAL 2,00"], calendar: cal)
    #expect(scan.date == nil)
}

@Test func fechaImposibleSaltaALaSiguienteValida() {
    let cal = madridCal()
    let scan = ReceiptParser.parse(lines: ["31/02/2026", "Fecha 05/03/2026"], calendar: cal)
    #expect(cal.dateComponents([.year, .month, .day], from: scan.date!) == DateComponents(year: 2026, month: 3, day: 5))
}

@Test func fechaISO() {
    let cal = madridCal()
    let scan = ReceiptParser.parse(lines: ["Fecha 2026-07-09", "TOTAL 2,00"], calendar: cal)
    #expect(cal.dateComponents([.year, .month, .day], from: scan.date!) == DateComponents(year: 2026, month: 7, day: 9))
}

@Test func fechaISOImposibleSeDescarta() {
    let cal = madridCal()
    #expect(ReceiptParser.parse(lines: ["2026-02-31"], calendar: cal).date == nil)
}
