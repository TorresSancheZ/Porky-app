// TestDataGeneratorStoreTests.swift
import Testing
import Foundation
import SwiftData
@testable import SharedKit

@MainActor
@Test func insertaMovimientosLigadosACategoriasYCuentasReales() throws {
    let suite = "test-\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }

    let container = try PorkyStore.makeContainer(inMemory: true)
    PorkyStore.seedIfNeeded(context: container.mainContext, defaults: defaults)

    let n = TestDataGenerator.insertGenerated(count: 250, container: container)
    #expect(n == 250)

    let txns = try container.mainContext.fetch(FetchDescriptor<Transaction>())
    #expect(txns.count == 250)
    #expect(txns.allSatisfy { $0.category != nil && $0.account != nil })
    #expect(txns.allSatisfy { $0.amount > 0 })
}

// El import por lotes debe insertar el total exacto aunque el recuento cruce varios
// lotes y el último sea parcial (1200 con lotes de 500 → 500 + 500 + 200).
@MainActor
@Test func insertaPorLotesElTotalExactoConUltimoLoteParcial() throws {
    let suite = "test-\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }

    let container = try PorkyStore.makeContainer(inMemory: true)
    PorkyStore.seedIfNeeded(context: container.mainContext, defaults: defaults)

    let n = TestDataGenerator.insertGenerated(count: 1200, container: container, batchSize: 500)
    #expect(n == 1200)

    let txns = try container.mainContext.fetch(FetchDescriptor<Transaction>())
    #expect(txns.count == 1200)
    #expect(txns.allSatisfy { $0.category != nil && $0.account != nil })
}

@MainActor
@Test func borraTodosLosMovimientosPeroNoCategoriasNiCuentas() throws {
    let suite = "test-\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }

    let container = try PorkyStore.makeContainer(inMemory: true)
    PorkyStore.seedIfNeeded(context: container.mainContext, defaults: defaults)
    _ = TestDataGenerator.insertGenerated(count: 100, container: container)

    let borradas = TestDataGenerator.deleteAllTransactions(container: container)
    #expect(borradas == 100)
    #expect((try container.mainContext.fetch(FetchDescriptor<Transaction>())).isEmpty)
    #expect(!(try container.mainContext.fetch(FetchDescriptor<SharedKit.Category>())).isEmpty)
    #expect(!(try container.mainContext.fetch(FetchDescriptor<SharedKit.Account>())).isEmpty)
}
