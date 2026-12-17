import Foundation

public struct AntSpending: Equatable, Sendable, Identifiable {
    public let categoryID: UUID
    public let count: Int
    public let total: Decimal
    public var id: UUID { categoryID }
    public init(categoryID: UUID, count: Int, total: Decimal) {
        self.categoryID = categoryID
        self.count = count
        self.total = total
    }
}

public enum AntSpendingDetector {
    private static let smallCeiling: Decimal = 10
    private static let minCount = 5
    private static let minTotal: Decimal = 20
    private static let topN = 3

    public static func detect(forMonth month: Date, transactions: [TransactionSnapshot],
                              calendar: Calendar = .current) -> [AntSpending] {
        var byCategory: [UUID: (count: Int, total: Decimal)] = [:]
        for t in transactions {
            guard t.type == .expense, t.amount <= smallCeiling, let id = t.categoryID,
                  calendar.isDate(t.date, equalTo: month, toGranularity: .month) else { continue }
            let cur = byCategory[id] ?? (0, 0)
            byCategory[id] = (cur.count + 1, cur.total + t.amount)
        }
        return byCategory
            .compactMap { id, agg -> AntSpending? in
                guard agg.count >= minCount, agg.total >= minTotal else { return nil }
                return AntSpending(categoryID: id, count: agg.count, total: agg.total)
            }
            .sorted { a, b in
                if a.total != b.total { return a.total > b.total }
                if a.count != b.count { return a.count > b.count }
                return a.categoryID.uuidString < b.categoryID.uuidString
            }
            .prefix(topN)
            .map { $0 }
    }
}
