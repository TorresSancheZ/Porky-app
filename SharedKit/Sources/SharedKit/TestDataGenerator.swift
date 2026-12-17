import Foundation

public struct GeneratedTransactionSpec: Sendable, Equatable {
    public let amount: Decimal
    public let type: TransactionType
    public let date: Date
    public let categoryName: String
    public let accountName: String
    public let note: String?
}

/// PRNG determinista (SplitMix64) para generar datos de prueba reproducibles.
private struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

public enum TestDataGenerator {
    private static let notes = [nil, "Compra", "Recibo", "Suscripción", "Varios", nil, nil]

    public static func generate(count: Int,
                                expenseCategoryNames: [String],
                                incomeCategoryNames: [String],
                                accountNames: [String],
                                now: Date,
                                yearsBack: Int = 5,
                                seed: UInt64 = 0x504F524B59) -> [GeneratedTransactionSpec] {
        guard count > 0, !accountNames.isEmpty,
              !expenseCategoryNames.isEmpty, !incomeCategoryNames.isEmpty else { return [] }

        var rng = SeededGenerator(seed: seed)
        let cal = Calendar(identifier: .gregorian)
        let lower = cal.date(byAdding: .year, value: -yearsBack, to: now) ?? now
        let span = now.timeIntervalSince(lower)

        var result: [GeneratedTransactionSpec] = []
        result.reserveCapacity(count)
        for _ in 0..<count {
            let isIncome = Int.random(in: 0..<100, using: &rng) < 15  // ~15% ingresos
            let type: TransactionType = isIncome ? .income : .expense
            let date = lower.addingTimeInterval(Double.random(in: 0...span, using: &rng))
            let amount: Decimal
            let category: String
            if isIncome {
                amount = Decimal(Int.random(in: 400...2500, using: &rng))
                category = incomeCategoryNames.randomElement(using: &rng)!
            } else {
                let cents = Int.random(in: 100...20000, using: &rng)  // 1,00 .. 200,00 €
                amount = Decimal(cents) / 100
                category = expenseCategoryNames.randomElement(using: &rng)!
            }
            result.append(GeneratedTransactionSpec(
                amount: amount, type: type, date: date,
                categoryName: category,
                accountName: accountNames.randomElement(using: &rng)!,
                note: notes.randomElement(using: &rng)!))
        }
        return result
    }
}

import SwiftData

extension TestDataGenerator {
    /// Punto de entrada para la UI: importa los movimientos de prueba **fuera del hilo
    /// principal** (`Task.detached`), por lotes y con memoria acotada. Devuelve el total
    /// insertado. La versión anterior corría síncrona en `@MainActor` e insertaba los
    /// 5.000 objetos en un solo contexto sin drenar el autorelease pool → pico de memoria
    /// que iOS mataba por jetsam.
    @discardableResult
    public static func importTestData(count: Int,
                                      container: ModelContainer,
                                      now: Date = .now,
                                      batchSize: Int = 500) async -> Int {
        await Task.detached(priority: .utility) {
            insertGenerated(count: count, container: container, now: now, batchSize: batchSize)
        }.value
    }

    /// Núcleo síncrono por lotes. Cada lote usa su propio `ModelContext` envuelto en
    /// `autoreleasepool`: al terminar el lote se liberan tanto los objetos insertados como
    /// los temporales, así el pico de memoria queda acotado a ~`batchSize` objetos en vez
    /// de a `count`. Pensado para ejecutarse desde `importTestData` (en segundo plano);
    /// los tests lo invocan directamente con un contenedor en memoria.
    @discardableResult
    static func insertGenerated(count: Int,
                                container: ModelContainer,
                                now: Date = .now,
                                batchSize: Int = 500) -> Int {
        let probe = ModelContext(container)
        let categories = (try? probe.fetch(FetchDescriptor<Category>())) ?? []
        let accounts = (try? probe.fetch(FetchDescriptor<Account>())) ?? []
        let expenseNames = categories.filter { $0.kind == .expense }.map(\.name)
        let incomeNames = categories.filter { $0.kind == .income }.map(\.name)
        let accountNames = accounts.map(\.name)
        guard !expenseNames.isEmpty, !incomeNames.isEmpty, !accountNames.isEmpty else { return 0 }

        let specs = generate(count: count, expenseCategoryNames: expenseNames,
                             incomeCategoryNames: incomeNames, accountNames: accountNames, now: now)

        let size = max(1, batchSize)
        var inserted = 0
        var start = 0
        while start < specs.count {
            let end = min(start + size, specs.count)
            inserted += autoreleasepool { () -> Int in
                let ctx = ModelContext(container)
                ctx.autosaveEnabled = false
                let cats = (try? ctx.fetch(FetchDescriptor<Category>())) ?? []
                let accs = (try? ctx.fetch(FetchDescriptor<Account>())) ?? []
                let catByName = Dictionary(cats.map { ($0.name, $0) }, uniquingKeysWith: { a, _ in a })
                let accByName = Dictionary(accs.map { ($0.name, $0) }, uniquingKeysWith: { a, _ in a })
                var n = 0
                for spec in specs[start..<end] {
                    let tx = Transaction(amount: spec.amount, type: spec.type, date: spec.date,
                                         note: spec.note, account: accByName[spec.accountName],
                                         category: catByName[spec.categoryName])
                    ctx.insert(tx)
                    n += 1
                }
                try? ctx.save()
                return n
            }
            start = end
        }
        return inserted
    }

    public static func deleteAllTransactions(container: ModelContainer, batchSize: Int = 500) -> Int {
        // Usa un `ModelContext` propio por lote (no el de la UI). Un contexto nuevo lee el
        // estado real del store —incluidas las altas hechas en contextos de fondo—, que un
        // `fetch` directo sobre el `mainContext` puede no reflejar (devolvía 0 aunque sí
        // había filas). `fetchLimit` + `autoreleasepool` acotan el pico de memoria.
        let size = max(1, batchSize)
        var deleted = 0
        while true {
            let n = autoreleasepool { () -> Int in
                let ctx = ModelContext(container)
                ctx.autosaveEnabled = false
                var desc = FetchDescriptor<Transaction>()
                desc.fetchLimit = size
                let batch = (try? ctx.fetch(desc)) ?? []
                for tx in batch { ctx.delete(tx) }
                if !batch.isEmpty { try? ctx.save() }
                return batch.count
            }
            if n == 0 { break }
            deleted += n
        }
        return deleted
    }
}
