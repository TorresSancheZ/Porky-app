import Foundation

public enum InsightKind: Sendable {
    case totalComparison, categoryComparison, projection, budget
}

public enum InsightSeverity: Sendable {
    case positive, info, warning
}

public struct Insight: Equatable, Sendable, Identifiable {
    public let id: String
    public let kind: InsightKind
    public let severity: InsightSeverity
    public let text: String
    public init(id: String, kind: InsightKind, severity: InsightSeverity, text: String) {
        self.id = id; self.kind = kind; self.severity = severity; self.text = text
    }
}

public struct CategorySnapshot: Equatable, Sendable, Identifiable {
    public let id: UUID
    public let name: String
    public let monthlyLimit: Decimal?
    public init(id: UUID, name: String, monthlyLimit: Decimal? = nil) {
        self.id = id; self.name = name; self.monthlyLimit = monthlyLimit
    }
}
