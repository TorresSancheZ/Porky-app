import Foundation
import SwiftData

@Model
public final class RecurringRule {
    public var id: UUID
    public var note: String?
    public var amount: Decimal
    public var typeRaw: String
    public var currencyCode: String
    public var startDate: Date
    public var frequencyRaw: String
    public var endKindRaw: String
    public var endDate: Date?
    public var maxOccurrences: Int?
    public var isPaused: Bool
    public var lastPreparedThrough: Date?
    public var category: Category?
    public var account: Account?
    @Relationship(deleteRule: .cascade, inverse: \PendingRecurrence.rule)
    public var pendings: [PendingRecurrence] = []

    public init(id: UUID = UUID(), note: String? = nil, amount: Decimal, type: TransactionType,
                currencyCode: String = "EUR", startDate: Date, frequency: RecurringFrequency,
                endKind: RecurringEndKind = .never, endDate: Date? = nil, maxOccurrences: Int? = nil,
                isPaused: Bool = false, lastPreparedThrough: Date? = nil,
                category: Category? = nil, account: Account? = nil) {
        self.id = id
        self.note = note
        self.amount = amount
        self.typeRaw = type.rawValue
        self.currencyCode = currencyCode
        self.startDate = startDate
        self.frequencyRaw = frequency.rawValue
        self.endKindRaw = endKind.rawValue
        self.endDate = endDate
        self.maxOccurrences = maxOccurrences
        self.isPaused = isPaused
        self.lastPreparedThrough = lastPreparedThrough
        self.category = category
        self.account = account
    }

    public var type: TransactionType {
        get { TransactionType(rawValue: typeRaw) ?? .expense }
        set { typeRaw = newValue.rawValue }
    }
    public var frequency: RecurringFrequency {
        get { RecurringFrequency(rawValue: frequencyRaw) ?? .monthly }
        set { frequencyRaw = newValue.rawValue }
    }
    public var endKind: RecurringEndKind {
        get { RecurringEndKind(rawValue: endKindRaw) ?? .never }
        set { endKindRaw = newValue.rawValue }
    }
}
