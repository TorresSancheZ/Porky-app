import Testing
import Foundation
@testable import SharedKit

private let enUS = Locale(identifier: "en_US")

@Test func moneyFormatBasico() {
    #expect(MoneyFormat.string(12.5, locale: enUS) == "12.50 €")
}

@Test func moneyFormatNegativoSinSigno() {
    #expect(MoneyFormat.string(-12.5, locale: enUS) == "-12.50 €")
}

@Test func moneyFormatConSignoPositivo() {
    #expect(MoneyFormat.string(5, signed: true, locale: enUS) == "+5.00 €")
}

@Test func moneyFormatConSignoNegativo() {
    #expect(MoneyFormat.string(-5, signed: true, locale: enUS) == "−5.00 €")
}

@Test func moneyFormatConSignoCeroEsPositivo() {
    #expect(MoneyFormat.string(0, signed: true, locale: enUS) == "+0.00 €")
}

@Test func moneyFormatOcultoEnmascara() {
    #expect(MoneyFormat.string(1234.56, hidden: true, locale: enUS) == "•••• €")
    #expect(MoneyFormat.string(-9, signed: true, hidden: true, locale: enUS) == "•••• €")
}

@Test func moneyFormatPrecisionVariable() {
    #expect(MoneyFormat.string(100, minFractionDigits: 0, maxFractionDigits: 2, locale: enUS) == "100 €")
    #expect(MoneyFormat.string(12.5, minFractionDigits: 0, maxFractionDigits: 2, locale: enUS) == "12.5 €")
}
