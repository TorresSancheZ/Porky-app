import Testing
import Foundation
import SwiftData
@testable import SharedKit

private func cal2() -> Calendar {
    var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "Europe/Madrid")!; return c
}
private func d2(_ y: Int, _ m: Int, _ day: Int) -> Date {
    cal2().date(from: DateComponents(year: y, month: m, day: day))!
}

@MainActor @Test func prepareDueGeneraPendientesYEsIdempotente() throws {
    let container = try PorkyStore.makeContainer(inMemory: true)
    let ctx = container.mainContext
    let cat = Category(name: "Vivienda", kind: .expense)
    let acc = Account(name: "Banco", type: .bank)
    ctx.insert(cat); ctx.insert(acc)
    let rule = RecurringRule(note: "Alquiler", amount: 800, type: .expense,
                             startDate: d2(2026, 1, 5), frequency: .monthly, category: cat, account: acc)
    ctx.insert(rule)
    try ctx.save()

    try RecurringService.prepareDue(context: ctx, now: d2(2026, 3, 10))
    let pend = try ctx.fetch(FetchDescriptor<PendingRecurrence>())
    #expect(pend.count == 3)                                   // ene/feb/mar día 5
    #expect(Set(pend.map { $0.dueDate }) == [d2(2026,1,5), d2(2026,2,5), d2(2026,3,5)])
    #expect(pend.allSatisfy { $0.amount == 800 && $0.note == "Alquiler" && $0.rule?.id == rule.id })
    #expect(rule.lastPreparedThrough == d2(2026, 3, 10))

    try RecurringService.prepareDue(context: ctx, now: d2(2026, 3, 10))   // idempotente
    #expect(try ctx.fetch(FetchDescriptor<PendingRecurrence>()).count == 3)
}

@MainActor @Test func prepareDueIgnoraReglasPausadas() throws {
    let container = try PorkyStore.makeContainer(inMemory: true)
    let ctx = container.mainContext
    let cat = Category(name: "X", kind: .expense); let acc = Account(name: "Y", type: .cash)
    ctx.insert(cat); ctx.insert(acc)
    let rule = RecurringRule(amount: 10, type: .expense, startDate: d2(2026, 1, 5),
                             frequency: .monthly, isPaused: true, category: cat, account: acc)
    ctx.insert(rule); try ctx.save()
    try RecurringService.prepareDue(context: ctx, now: d2(2026, 3, 10))
    #expect(try ctx.fetch(FetchDescriptor<PendingRecurrence>()).isEmpty)
}
