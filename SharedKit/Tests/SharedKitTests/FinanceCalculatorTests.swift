import Testing
import Foundation
@testable import SharedKit

@Test func balanceSumaIngresosYRestaGastos() {
    let txns = [
        TransactionSnapshot(amount: 100, type: .income),
        TransactionSnapshot(amount: 30, type: .expense),
        TransactionSnapshot(amount: 12.50, type: .expense),
    ]
    let balance = FinanceCalculator.currentBalance(initialBalance: 50, transactions: txns)
    #expect(balance == Decimal(string: "107.50")!)
}

@Test func balanceSinMovimientosEsElInicial() {
    let balance = FinanceCalculator.currentBalance(initialBalance: 200, transactions: [])
    #expect(balance == 200)
}

@Test func gastoPorCategoriaSumaSoloGastos() {
    let comida = UUID()
    let transporte = UUID()
    let txns = [
        TransactionSnapshot(amount: 40, type: .expense, categoryID: comida),
        TransactionSnapshot(amount: 10, type: .expense, categoryID: comida),
        TransactionSnapshot(amount: 25, type: .expense, categoryID: transporte),
        TransactionSnapshot(amount: 999, type: .income, categoryID: comida),
    ]
    let totales = FinanceCalculator.totalExpensesByCategory(txns)
    #expect(totales[comida] == 50)
    #expect(totales[transporte] == 25)
}

@Test func gastoPorCategoriaIgnoraSinCategoria() {
    let txns = [TransactionSnapshot(amount: 40, type: .expense, categoryID: nil)]
    #expect(FinanceCalculator.totalExpensesByCategory(txns).isEmpty)
}
