import Foundation

public struct TransactionSnapshot: Equatable, Sendable {
    public let amount: Decimal
    public let type: TransactionType
    public let categoryID: UUID?
    public let date: Date

    public init(amount: Decimal, type: TransactionType, categoryID: UUID? = nil, date: Date = .now) {
        self.amount = amount
        self.type = type
        self.categoryID = categoryID
        self.date = date
    }
}
