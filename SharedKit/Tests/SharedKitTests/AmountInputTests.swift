import Testing
import Foundation
@testable import SharedKit

@Test func acumulaDigitosComoCentimos() {
    var input = AmountInput()
    input.append(digit: 4)
    input.append(digit: 2)
    input.append(digit: 1)
    input.append(digit: 0)
    #expect(input.decimalValue == Decimal(string: "42.10")!)
}

@Test func borrarQuitaUltimoDigito() {
    var input = AmountInput(decimal: Decimal(string: "42.10")!)
    input.deleteLast()
    #expect(input.decimalValue == Decimal(string: "4.21")!)
}

@Test func ignoraDigitosPorEncimaDelTope() {
    var input = AmountInput(cents: 99_999_999)
    input.append(digit: 9)
    #expect(input.cents == 99_999_999)
}

@Test func clearVuelveACero() {
    var input = AmountInput(cents: 1234)
    input.clear()
    #expect(input.cents == 0)
    #expect(input.decimalValue == 0)
}
