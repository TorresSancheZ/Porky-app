import Foundation

public enum BackupError: Error, Equatable, Sendable {
    case corruptData
    case notAPorkyBackup
    case unsupportedVersion(Int)
}

public enum BackupDecimal {
    private static let posix = Locale(identifier: "en_US_POSIX")
    public static func string(_ d: Decimal) -> String {
        NSDecimalNumber(decimal: d).description(withLocale: posix)
    }
    public static func decimal(_ s: String) throws -> Decimal {
        guard let d = Decimal(string: s, locale: posix) else { throw BackupError.corruptData }
        return d
    }
}

public struct BackupFile: Codable, Equatable, Sendable {
    public let formatVersion: Int
    public let exportedAt: Date
    public let appVersion: String
    public let accounts: [BackupAccount]
    public let categories: [BackupCategory]
    public let tags: [BackupTag]
    public let savingsGoals: [BackupSavingsGoal]
    public let savingsContributions: [BackupSavingsContribution]
    public let transactions: [BackupTransaction]

    public init(formatVersion: Int, exportedAt: Date, appVersion: String,
                accounts: [BackupAccount], categories: [BackupCategory], tags: [BackupTag],
                savingsGoals: [BackupSavingsGoal], savingsContributions: [BackupSavingsContribution],
                transactions: [BackupTransaction]) {
        self.formatVersion = formatVersion
        self.exportedAt = exportedAt
        self.appVersion = appVersion
        self.accounts = accounts
        self.categories = categories
        self.tags = tags
        self.savingsGoals = savingsGoals
        self.savingsContributions = savingsContributions
        self.transactions = transactions
    }
}

public struct BackupAccount: Codable, Equatable, Sendable {
    public let id: UUID, name: String, type: String, currencyCode: String
    public let initialBalance: String, icon: String, colorHex: String
    public init(id: UUID, name: String, type: String, currencyCode: String,
                initialBalance: String, icon: String, colorHex: String) {
        self.id = id
        self.name = name
        self.type = type
        self.currencyCode = currencyCode
        self.initialBalance = initialBalance
        self.icon = icon
        self.colorHex = colorHex
    }
}

public struct BackupCategory: Codable, Equatable, Sendable {
    public let id: UUID, name: String, kind: String, icon: String, colorHex: String
    public let monthlyLimit: String?
    public init(id: UUID, name: String, kind: String, icon: String, colorHex: String, monthlyLimit: String?) {
        self.id = id
        self.name = name
        self.kind = kind
        self.icon = icon
        self.colorHex = colorHex
        self.monthlyLimit = monthlyLimit
    }
}

public struct BackupTag: Codable, Equatable, Sendable {
    public let id: UUID, name: String, colorHex: String
    public init(id: UUID, name: String, colorHex: String) {
        self.id = id
        self.name = name
        self.colorHex = colorHex
    }
}

public struct BackupSavingsGoal: Codable, Equatable, Sendable {
    public let id: UUID, name: String, targetAmount: String, currencyCode: String
    public let deadline: Date?, icon: String, colorHex: String
    public init(id: UUID, name: String, targetAmount: String, currencyCode: String,
                deadline: Date?, icon: String, colorHex: String) {
        self.id = id
        self.name = name
        self.targetAmount = targetAmount
        self.currencyCode = currencyCode
        self.deadline = deadline
        self.icon = icon
        self.colorHex = colorHex
    }
}

public struct BackupSavingsContribution: Codable, Equatable, Sendable {
    public let id: UUID, amount: String, date: Date, goalID: UUID?
    public init(id: UUID, amount: String, date: Date, goalID: UUID?) {
        self.id = id
        self.amount = amount
        self.date = date
        self.goalID = goalID
    }
}

public struct BackupTransaction: Codable, Equatable, Sendable {
    public let id: UUID, amount: String, type: String, currencyCode: String, date: Date
    public let note: String?, accountID: UUID?, categoryID: UUID?, tagIDs: [UUID]
    public init(id: UUID, amount: String, type: String, currencyCode: String, date: Date,
                note: String?, accountID: UUID?, categoryID: UUID?, tagIDs: [UUID]) {
        self.id = id
        self.amount = amount
        self.type = type
        self.currencyCode = currencyCode
        self.date = date
        self.note = note
        self.accountID = accountID
        self.categoryID = categoryID
        self.tagIDs = tagIDs
    }
}
