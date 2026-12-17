import Testing
import Foundation
import SwiftData
@testable import SharedKit

@MainActor
private func seedFixture(_ ctx: ModelContext) throws {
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
}

@MainActor @Test func exportIncluyeEntidadesYRelaciones() throws {
    let container = try PorkyStore.makeContainer(inMemory: true)
    let ctx = container.mainContext
    try seedFixture(ctx)

    let data = try BackupCodec.export(from: ctx)
    let dec = JSONDecoder(); dec.dateDecodingStrategy = .iso8601
    let file = try dec.decode(BackupFile.self, from: data)

    #expect(file.formatVersion == 1)
    #expect(file.accounts.count == 1)
    #expect(file.categories.count == 1)
    #expect(file.tags.count == 1)
    #expect(file.savingsGoals.count == 1)
    #expect(file.savingsContributions.count == 1)
    #expect(file.transactions.count == 1)
    let t = file.transactions.first!
    #expect(try BackupDecimal.decimal(t.amount) == Decimal(string: "85.50")!)
    #expect(t.type == "expense")
    #expect(t.accountID == file.accounts.first!.id)
    #expect(t.categoryID == file.categories.first!.id)
    #expect(t.tagIDs == [file.tags.first!.id])
    #expect(file.savingsContributions.first!.goalID == file.savingsGoals.first!.id)
}
