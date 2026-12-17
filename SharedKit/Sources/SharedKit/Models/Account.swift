import Foundation
import SwiftData

@Model
public final class Account {
    public var id: UUID
    public var name: String
    public var typeRaw: String
    public var currencyCode: String
    public var initialBalance: Decimal
    public var icon: String
    public var colorHex: String
    @Relationship(deleteRule: .nullify, inverse: \Transaction.account)
    public var transactions: [Transaction] = []
    @Relationship(deleteRule: .nullify, inverse: \RecurringRule.account)
    public var recurringRules: [RecurringRule] = []
    @Relationship(deleteRule: .nullify, inverse: \PendingRecurrence.account)
    public var pendingRecurrences: [PendingRecurrence] = []

    public init(id: UUID = UUID(), name: String, type: AccountType, currencyCode: String = "EUR",
                initialBalance: Decimal = 0, icon: String = "creditcard", colorHex: String = "#7AA2FF") {
        self.id = id
        self.name = name
        self.typeRaw = type.rawValue
        self.currencyCode = currencyCode
        self.initialBalance = initialBalance
        self.icon = icon
        self.colorHex = colorHex
    }

    public var type: AccountType {
        get { AccountType(rawValue: typeRaw) ?? .cash }
        set { typeRaw = newValue.rawValue }
    }
}
