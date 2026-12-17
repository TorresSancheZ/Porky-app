import Foundation
import SwiftData

@Model
public final class PendingRecurrence {
    public var id: UUID
    public var dueDate: Date
    public var amount: Decimal
    public var typeRaw: String
    public var currencyCode: String
    public var note: String?
    public var category: Category?
    public var account: Account?
    public var rule: RecurringRule?

    public init(id: UUID = UUID(), dueDate: Date, amount: Decimal, type: TransactionType,
                currencyCode: String = "EUR", note: String? = nil,
                category: Category? = nil, account: Account? = nil, rule: RecurringRule? = nil) {
        self.id = id
        self.dueDate = dueDate
        self.amount = amount
        self.typeRaw = type.rawValue
        self.currencyCode = currencyCode
        self.note = note
        self.category = category
        self.account = account
        self.rule = rule
    }

    public var type: TransactionType {
        get { TransactionType(rawValue: typeRaw) ?? .expense }
        set { typeRaw = newValue.rawValue }
    }
}
