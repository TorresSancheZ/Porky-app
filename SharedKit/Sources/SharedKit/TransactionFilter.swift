import Foundation

public struct TransactionFilter: Equatable, Sendable {
    public var searchText: String = ""
    public var categoryID: UUID?
    public var accountID: UUID?
    public var tagID: UUID?
    public var type: TransactionType?
    public var dateRange: ClosedRange<Date>?

    public init() {}

    public var isEmpty: Bool {
        searchText.isEmpty && categoryID == nil && accountID == nil
            && tagID == nil && type == nil && dateRange == nil
    }

    /// Comprueba si un movimiento (descrito por sus campos) cumple el filtro.
    public func matches(type txType: TransactionType, categoryID: UUID?, accountID: UUID?,
                        tagIDs: [UUID], note: String?, date: Date) -> Bool {
        if let f = self.type, f != txType { return false }
        if let f = self.categoryID, f != categoryID { return false }
        if let f = self.accountID, f != accountID { return false }
        if let f = self.tagID, !tagIDs.contains(f) { return false }
        if let range = dateRange, !range.contains(date) { return false }
        if !searchText.isEmpty {
            let haystack = note ?? ""
            if haystack.range(of: searchText, options: .caseInsensitive) == nil { return false }
        }
        return true
    }
}
