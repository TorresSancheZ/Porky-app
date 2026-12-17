import Testing
import Foundation
import SwiftData
@testable import SharedKit

@MainActor @Test func seedNoSiembraSiFlagYaMarcado() throws {
    let suite = "test-\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }
    defaults.set(true, forKey: PorkyStore.seededOrRestoredKey)

    let container = try PorkyStore.makeContainer(inMemory: true)
    let ctx = container.mainContext
    PorkyStore.seedIfNeeded(context: ctx, defaults: defaults)
    #expect(try ctx.fetch(FetchDescriptor<SharedKit.Category>()).isEmpty)
}

@MainActor @Test func seedSiembraYMarcaLaPrimeraVez() throws {
    let suite = "test-\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suite)!
    defer { defaults.removePersistentDomain(forName: suite) }

    let container = try PorkyStore.makeContainer(inMemory: true)
    let ctx = container.mainContext
    PorkyStore.seedIfNeeded(context: ctx, defaults: defaults)
    #expect(!(try ctx.fetch(FetchDescriptor<SharedKit.Category>()).isEmpty))
    #expect(defaults.bool(forKey: PorkyStore.seededOrRestoredKey))
}
