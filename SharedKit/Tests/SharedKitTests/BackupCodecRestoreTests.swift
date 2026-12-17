import Testing
import Foundation
import SwiftData
@testable import SharedKit

@MainActor
private func fixtureData() throws -> Data {
    let container = try PorkyStore.makeContainer(inMemory: true)
    let ctx = container.mainContext
    let acc = Account(name: "Banco", type: .bank, initialBalance: 100)
    let cat = Category(name: "Comida", kind: .expense)
    let tag = Tag(name: "viaje")
    ctx.insert(acc); ctx.insert(cat); ctx.insert(tag)
    let tx = Transaction(amount: Decimal(string: "85.50")!, type: .expense, date: .now, note: "Shell",
                         account: acc, category: cat)
    tx.tags = [tag]
    ctx.insert(tx)
    let goal = SavingsGoal(name: "Japón", targetAmount: 3000)
    ctx.insert(goal)
    ctx.insert(SavingsContribution(amount: 150, date: .now, goal: goal))
    try ctx.save()
    return try BackupCodec.export(from: ctx)
}

private func encode(_ file: BackupFile) throws -> Data {
    let enc = JSONEncoder(); enc.dateEncodingStrategy = .iso8601
    return try enc.encode(file)
}

private func emptyFile(version: Int) -> BackupFile {
    BackupFile(formatVersion: version, exportedAt: .now, appVersion: "1.0",
               accounts: [], categories: [], tags: [], savingsGoals: [], savingsContributions: [], transactions: [])
}

@MainActor @Test func restoreRoundTripReconstruyeGrafo() throws {
    let data = try fixtureData()
    let container = try PorkyStore.makeContainer(inMemory: true)
    let ctx = container.mainContext
    try BackupCodec.restore(from: data, into: ctx)

    let txs = try ctx.fetch(FetchDescriptor<Transaction>())
    #expect(txs.count == 1)
    let t = txs.first!
    #expect(t.amount == Decimal(string: "85.50")!)
    #expect(t.account?.name == "Banco")
    #expect(t.category?.name == "Comida")
    #expect(t.tags.map(\.name) == ["viaje"])
    let contribs = try ctx.fetch(FetchDescriptor<SavingsContribution>())
    #expect(contribs.first?.goal?.name == "Japón")
}

@MainActor @Test func restoreReemplazaLoExistente() throws {
    let container = try PorkyStore.makeContainer(inMemory: true)
    let ctx = container.mainContext
    ctx.insert(Account(name: "Viejo", type: .cash)); try ctx.save()
    let file = BackupFile(formatVersion: 1, exportedAt: .now, appVersion: "1.0",
        accounts: [BackupAccount(id: UUID(), name: "Nuevo", type: "bank", currencyCode: "EUR",
                                 initialBalance: "0", icon: "creditcard", colorHex: "#FFFFFF")],
        categories: [], tags: [], savingsGoals: [], savingsContributions: [], transactions: [])
    try BackupCodec.restore(from: encode(file), into: ctx)
    #expect(try ctx.fetch(FetchDescriptor<Account>()).map(\.name) == ["Nuevo"])
}

@MainActor @Test func restoreVersionFuturaLanzaYNoBorra() throws {
    let container = try PorkyStore.makeContainer(inMemory: true)
    let ctx = container.mainContext
    ctx.insert(Account(name: "Intacto", type: .cash)); try ctx.save()
    #expect(throws: BackupError.unsupportedVersion(999)) {
        try BackupCodec.restore(from: encode(emptyFile(version: 999)), into: ctx)
    }
    #expect(try ctx.fetch(FetchDescriptor<Account>()).map(\.name) == ["Intacto"])
}

@MainActor @Test func restoreJSONCorruptoLanzaYNoBorra() throws {
    let container = try PorkyStore.makeContainer(inMemory: true)
    let ctx = container.mainContext
    ctx.insert(Account(name: "Intacto", type: .cash)); try ctx.save()
    #expect(throws: BackupError.corruptData) {
        try BackupCodec.restore(from: Data("no soy un backup".utf8), into: ctx)
    }
    #expect(try ctx.fetch(FetchDescriptor<Account>()).count == 1)
}

@MainActor @Test func restoreCopiaVaciaDejaTodoVacio() throws {
    let container = try PorkyStore.makeContainer(inMemory: true)
    let ctx = container.mainContext
    ctx.insert(Account(name: "Viejo", type: .cash)); try ctx.save()
    try BackupCodec.restore(from: encode(emptyFile(version: 1)), into: ctx)
    #expect(try ctx.fetch(FetchDescriptor<Account>()).isEmpty)
}

@MainActor @Test func restoreDatoInvalidoTrasBorradoHaceRollback() throws {
    let container = try PorkyStore.makeContainer(inMemory: true)
    let ctx = container.mainContext
    ctx.insert(Account(name: "Intacto", type: .cash))
    try ctx.save()

    let file = BackupFile(formatVersion: 1, exportedAt: .now, appVersion: "1.0",
        accounts: [BackupAccount(id: UUID(), name: "Nuevo", type: "bank", currencyCode: "EUR",
                                 initialBalance: "0", icon: "creditcard", colorHex: "#FFFFFF")],
        categories: [], tags: [], savingsGoals: [], savingsContributions: [],
        transactions: [BackupTransaction(id: UUID(), amount: "10", type: "tipo-invalido",
                                         currencyCode: "EUR", date: .now, note: nil,
                                         accountID: nil, categoryID: nil, tagIDs: [])])

    #expect(throws: BackupError.corruptData) {
        try BackupCodec.restore(from: encode(file), into: ctx)
    }
    // Rollback debe revertir el deleteAll + la inserción parcial: solo queda lo previo.
    #expect(try ctx.fetch(FetchDescriptor<Account>()).map(\.name) == ["Intacto"])
}
