import Foundation
import SwiftData

@Model
public final class Category {
    public var id: UUID
    public var name: String
    public var kindRaw: String
    public var icon: String
    public var colorHex: String
    public var monthlyLimit: Decimal?
    @Relationship(deleteRule: .nullify, inverse: \Transaction.category)
    public var transactions: [Transaction] = []
    @Relationship(deleteRule: .nullify, inverse: \RecurringRule.category)
    public var recurringRules: [RecurringRule] = []
    @Relationship(deleteRule: .nullify, inverse: \PendingRecurrence.category)
    public var pendingRecurrences: [PendingRecurrence] = []

    public init(id: UUID = UUID(), name: String, kind: CategoryKind,
                icon: String = "tag", colorHex: String = "#5AD17A", monthlyLimit: Decimal? = nil) {
        self.id = id
        self.name = name
        self.kindRaw = kind.rawValue
        self.icon = icon
        self.colorHex = colorHex
        self.monthlyLimit = monthlyLimit
    }

    public var kind: CategoryKind {
        get { CategoryKind(rawValue: kindRaw) ?? .expense }
        set { kindRaw = newValue.rawValue }
    }
}
