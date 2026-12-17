import Testing
import Foundation
import SwiftData
@testable import SharedKit

@MainActor
@Test func contenedorEnMemoriaPersisteYRecuperaUnaCuenta() throws {
    let container = try PorkyStore.makeContainer(inMemory: true)
    let context = container.mainContext

    context.insert(Account(name: "Banco", type: .bank, initialBalance: 100))
    try context.save()

    let cuentas = try context.fetch(FetchDescriptor<Account>())
    #expect(cuentas.count == 1)
    #expect(cuentas.first?.name == "Banco")
    #expect(cuentas.first?.initialBalance == 100)
    #expect(cuentas.first?.type == .bank)
}
