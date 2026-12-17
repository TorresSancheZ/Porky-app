import Foundation
import SwiftData

public enum PorkyStore {
    public static let appGroupID = "group.com.ivan.porky"

    public static let schema = Schema([
        Account.self,
        Category.self,
        Transaction.self,
        Tag.self,
        SavingsGoal.self,
        SavingsContribution.self,
        RecurringRule.self,
        PendingRecurrence.self,
    ])

    @MainActor
    public static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        let configuration: ModelConfiguration
        if inMemory {
            configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        } else {
            // Store compartido vía App Group para que la app y los widgets lean lo mismo.
            // Si el grupo no está provisionado (p. ej. primer arranque sin firma), cae al
            // directorio de soporte de la app para no bloquear.
            let groupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID)
            #if DEBUG
            if groupURL == nil {
                // Normal en simulador o sin la capability provisionada: no es fatal,
                // el fallback usa el contenedor local de la app.
                print("⚠️ App Group '\(appGroupID)' no disponible; usando el contenedor local de la app.")
            }
            #endif
            let baseURL = groupURL ?? URL.applicationSupportDirectory
            let storeURL = baseURL.appending(path: "Porky.store")
            configuration = ModelConfiguration(schema: schema, url: storeURL)
        }
        return try ModelContainer(for: schema, configurations: [configuration])
    }

    public static let seededOrRestoredKey = "hasSeededOrRestored"

    public static func markSeededOrRestored(defaults: UserDefaults = .standard) {
        defaults.set(true, forKey: seededOrRestoredKey)
    }

    /// Siembra el set inicial (SeedData) solo si no existe ninguna Category ni Account
    /// y el flag `hasSeededOrRestored` no está ya marcado (p. ej. tras un restore).
    /// Idempotente: si ya hay datos o el flag está marcado, no hace nada.
    @MainActor
    public static func seedIfNeeded(context: ModelContext, defaults: UserDefaults = .standard) {
        guard !defaults.bool(forKey: seededOrRestoredKey) else { return }

        let categoryCount = (try? context.fetchCount(FetchDescriptor<Category>())) ?? 0
        let accountCount = (try? context.fetchCount(FetchDescriptor<Account>())) ?? 0
        guard categoryCount == 0, accountCount == 0 else {
            // Instalación previa con datos: marcar para no sembrar en el futuro.
            markSeededOrRestored(defaults: defaults)
            return
        }

        for spec in SeedData.categories {
            context.insert(Category(name: spec.name, kind: spec.kind, icon: spec.icon, colorHex: spec.colorHex))
        }
        for spec in SeedData.accounts {
            context.insert(Account(name: spec.name, type: spec.type, icon: spec.icon, colorHex: spec.colorHex))
        }
        try? context.save()
        markSeededOrRestored(defaults: defaults)
    }
}
