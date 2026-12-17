import Foundation
import SwiftData

@Model
public final class Transaction {
    public var id: UUID
    public var amount: Decimal
    public var typeRaw: String
    public var currencyCode: String
    public var date: Date
    public var note: String?
    @Attribute(.externalStorage) public var receiptImageData: Data?
    public var account: Account?
    public var category: Category?
    @Relationship(inverse: \Tag.transactions)
    public var tags: [Tag] = []

    public init(id: UUID = UUID(), amount: Decimal, type: TransactionType, currencyCode: String = "EUR",
                date: Date = .now, note: String? = nil, account: Account? = nil, category: Category? = nil) {
        self.id = id
        self.amount = amount
        self.typeRaw = type.rawValue
        self.currencyCode = currencyCode
        self.date = date
        self.note = note
        self.account = account
        self.category = category
    }

    public var type: TransactionType {
        get { TransactionType(rawValue: typeRaw) ?? .expense }
        set { typeRaw = newValue.rawValue }
    }

    /// Conversión a valor ligero para la lógica de cálculo.
    public var snapshot: TransactionSnapshot {
        TransactionSnapshot(amount: amount, type: type, categoryID: category?.id, date: date)
    }
}
