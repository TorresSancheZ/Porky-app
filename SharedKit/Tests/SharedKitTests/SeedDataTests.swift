import Testing
import Foundation
import SwiftData
@testable import SharedKit

@MainActor
@Test func seedIfNeededInsertaElSetInicialEnStoreVacio() throws {
    let suite = "test-\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }

    let container = try PorkyStore.makeContainer(inMemory: true)
    let context = container.mainContext

    PorkyStore.seedIfNeeded(context: context, defaults: defaults)

    let categorias = try context.fetch(FetchDescriptor<SharedKit.Category>())
    let cuentas = try context.fetch(FetchDescriptor<Account>())
    #expect(categorias.count == SeedData.categories.count)
    #expect(cuentas.count == 1)
    #expect(categorias.contains { $0.name == "Comida" && $0.kind == .expense })
    #expect(categorias.contains { $0.name == "Nómina" && $0.kind == .income })
}

@MainActor
@Test func seedIfNeededEsIdempotente() throws {
    let suite = "test-\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }

    let container = try PorkyStore.makeContainer(inMemory: true)
    let context = container.mainContext

    PorkyStore.seedIfNeeded(context: context, defaults: defaults)
    PorkyStore.seedIfNeeded(context: context, defaults: defaults)

    let categorias = try context.fetch(FetchDescriptor<SharedKit.Category>())
    #expect(categorias.count == SeedData.categories.count)
}

@MainActor
@Test func seedIfNeededNoSiembraSiYaHayCuentas() throws {
    let suite = "test-\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }

    let container = try PorkyStore.makeContainer(inMemory: true)
    let context = container.mainContext
    context.insert(Account(name: "Mi banco", type: .bank))
    try context.save()

    PorkyStore.seedIfNeeded(context: context, defaults: defaults)

    let categorias = try context.fetch(FetchDescriptor<SharedKit.Category>())
    #expect(categorias.isEmpty)
}

@MainActor
@Test func seedIfNeededNoSiembraSiYaHayCategorias() throws {
    let suite = "test-\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }

    let container = try PorkyStore.makeContainer(inMemory: true)
    let context = container.mainContext
    context.insert(Category(name: "Mía", kind: .expense))
    try context.save()

    PorkyStore.seedIfNeeded(context: context, defaults: defaults)

    let cuentas = try context.fetch(FetchDescriptor<Account>())
    #expect(cuentas.isEmpty)
}
