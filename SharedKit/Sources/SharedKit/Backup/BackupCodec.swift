import Foundation
import SwiftData

public enum BackupCodec {
    public static let currentFormatVersion = 1

    @MainActor
    public static func export(from context: ModelContext) throws -> Data {
        let accounts = try context.fetch(FetchDescriptor<Account>())
        let categories = try context.fetch(FetchDescriptor<Category>())
        let tags = try context.fetch(FetchDescriptor<Tag>())
        let goals = try context.fetch(FetchDescriptor<SavingsGoal>())
        let contributions = try context.fetch(FetchDescriptor<SavingsContribution>())
        let transactions = try context.fetch(FetchDescriptor<Transaction>())

        let file = BackupFile(
            formatVersion: currentFormatVersion,
            exportedAt: .now,
            appVersion: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0",
            accounts: accounts.map {
                BackupAccount(id: $0.id, name: $0.name, type: $0.type.rawValue, currencyCode: $0.currencyCode,
                              initialBalance: BackupDecimal.string($0.initialBalance), icon: $0.icon, colorHex: $0.colorHex)
            },
            categories: categories.map {
                BackupCategory(id: $0.id, name: $0.name, kind: $0.kind.rawValue, icon: $0.icon, colorHex: $0.colorHex,
                               monthlyLimit: $0.monthlyLimit.map(BackupDecimal.string))
            },
            tags: tags.map { BackupTag(id: $0.id, name: $0.name, colorHex: $0.colorHex) },
            savingsGoals: goals.map {
                BackupSavingsGoal(id: $0.id, name: $0.name, targetAmount: BackupDecimal.string($0.targetAmount),
                                  currencyCode: $0.currencyCode, deadline: $0.deadline, icon: $0.icon, colorHex: $0.colorHex)
            },
            savingsContributions: contributions.map {
                BackupSavingsContribution(id: $0.id, amount: BackupDecimal.string($0.amount), date: $0.date, goalID: $0.goal?.id)
            },
            transactions: transactions.map { t in
                BackupTransaction(id: t.id, amount: BackupDecimal.string(t.amount), type: t.type.rawValue,
                                  currencyCode: t.currencyCode, date: t.date, note: t.note,
                                  accountID: t.account?.id, categoryID: t.category?.id, tagIDs: t.tags.map(\.id))
            })

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(file)
    }

    @MainActor
    public static func restore(from data: Data, into context: ModelContext) throws {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let file: BackupFile
        do { file = try decoder.decode(BackupFile.self, from: data) }
        catch { throw BackupError.corruptData }

        guard file.formatVersion >= 1 else { throw BackupError.notAPorkyBackup }
        guard file.formatVersion <= currentFormatVersion else {
            throw BackupError.unsupportedVersion(file.formatVersion)
        }

        let previousAutosave = context.autosaveEnabled
        context.autosaveEnabled = false
        defer { context.autosaveEnabled = previousAutosave }

        do {
            try deleteAll(in: context)

            var accountsByID: [UUID: Account] = [:]
            for dto in file.accounts {
                guard let type = AccountType(rawValue: dto.type) else { throw BackupError.corruptData }
                let a = Account(id: dto.id, name: dto.name, type: type, currencyCode: dto.currencyCode,
                                initialBalance: try BackupDecimal.decimal(dto.initialBalance), icon: dto.icon, colorHex: dto.colorHex)
                context.insert(a); accountsByID[a.id] = a
            }
            var categoriesByID: [UUID: Category] = [:]
            for dto in file.categories {
                guard let kind = CategoryKind(rawValue: dto.kind) else { throw BackupError.corruptData }
                let c = Category(id: dto.id, name: dto.name, kind: kind, icon: dto.icon, colorHex: dto.colorHex,
                                 monthlyLimit: try dto.monthlyLimit.map(BackupDecimal.decimal))
                context.insert(c); categoriesByID[c.id] = c
            }
            var tagsByID: [UUID: Tag] = [:]
            for dto in file.tags {
                let t = Tag(id: dto.id, name: dto.name, colorHex: dto.colorHex)
                context.insert(t); tagsByID[t.id] = t
            }
            var goalsByID: [UUID: SavingsGoal] = [:]
            for dto in file.savingsGoals {
                let g = SavingsGoal(id: dto.id, name: dto.name, targetAmount: try BackupDecimal.decimal(dto.targetAmount),
                                    currencyCode: dto.currencyCode, deadline: dto.deadline, icon: dto.icon, colorHex: dto.colorHex)
                context.insert(g); goalsByID[g.id] = g
            }
            for dto in file.savingsContributions {
                let c = SavingsContribution(id: dto.id, amount: try BackupDecimal.decimal(dto.amount), date: dto.date,
                                            goal: dto.goalID.flatMap { goalsByID[$0] })
                context.insert(c)
            }
            for dto in file.transactions {
                guard let type = TransactionType(rawValue: dto.type) else { throw BackupError.corruptData }
                let t = Transaction(id: dto.id, amount: try BackupDecimal.decimal(dto.amount), type: type,
                                    currencyCode: dto.currencyCode, date: dto.date, note: dto.note,
                                    account: dto.accountID.flatMap { accountsByID[$0] },
                                    category: dto.categoryID.flatMap { categoriesByID[$0] })
                t.tags = dto.tagIDs.compactMap { tagsByID[$0] }
                context.insert(t)
            }

            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }

    @MainActor
    private static func deleteAll(in context: ModelContext) throws {
        try deleteAll(Transaction.self, in: context)
        try deleteAll(SavingsContribution.self, in: context)
        try deleteAll(SavingsGoal.self, in: context)
        try deleteAll(Tag.self, in: context)
        try deleteAll(Category.self, in: context)
        try deleteAll(Account.self, in: context)
    }

    @MainActor
    private static func deleteAll<T: PersistentModel>(_ type: T.Type, in context: ModelContext) throws {
        for x in try context.fetch(FetchDescriptor<T>()) { context.delete(x) }
    }
}
