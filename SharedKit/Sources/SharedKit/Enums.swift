import Foundation

public enum AccountType: String, Codable, CaseIterable, Sendable {
    case cash, bank, card
}

public enum CategoryKind: String, Codable, CaseIterable, Sendable {
    case expense, income
}

public enum TransactionType: String, Codable, CaseIterable, Sendable {
    case expense, income
}
