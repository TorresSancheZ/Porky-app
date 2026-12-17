import Testing
import Foundation
import SwiftData
@testable import SharedKit

@MainActor @Test func reglaYPendienteConCascade() throws {
    let container = try PorkyStore.makeContainer(inMemory: true)
    let ctx = container.mainContext
    let cat = Category(name: "Vivienda", kind: .expense)
    let acc = Account(name: "Banco", type: .bank)
    ctx.insert(cat); ctx.insert(acc)
    let rule = RecurringRule(note: "Alquiler", amount: 800, type: .expense,
                             startDate: .now, frequency: .monthly, category: cat, account: acc)
    ctx.insert(rule)
    let pending = PendingRecurrence(dueDate: .now, amount: 800, type: .expense,
                                    note: "Alquiler", category: cat, account: acc, rule: rule)
    ctx.insert(pending)
    try ctx.save()

    #expect(try ctx.fetch(FetchDescriptor<RecurringRule>()).count == 1)
    #expect(try ctx.fetch(FetchDescriptor<PendingRecurrence>()).count == 1)
    #expect(rule.frequency == .monthly)
    #expect(pending.rule?.note == "Alquiler")

    // Cascade: borrar la regla borra su pendiente.
    ctx.delete(rule)
    try ctx.save()
    #expect(try ctx.fetch(FetchDescriptor<PendingRecurrence>()).isEmpty)
}

@MainActor @Test func borrarCategoriaNullificaEnReglaYPendiente() throws {
    let container = try PorkyStore.makeContainer(inMemory: true)
    let ctx = container.mainContext
    let cat = Category(name: "Vivienda", kind: .expense)
    let acc = Account(name: "Banco", type: .bank)
    ctx.insert(cat); ctx.insert(acc)
    let rule = RecurringRule(amount: 800, type: .expense, startDate: .now, frequency: .monthly,
                             category: cat, account: acc)
    ctx.insert(rule)
    let pending = PendingRecurrence(dueDate: .now, amount: 800, type: .expense,
                                    category: cat, account: acc, rule: rule)
    ctx.insert(pending)
    try ctx.save()

    ctx.delete(cat)
    try ctx.save()
    #expect(rule.category == nil)
    #expect(pending.category == nil)
    #expect(rule.account != nil)
}
