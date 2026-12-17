import Foundation
import SwiftData

@Model
public final class SavingsGoal {
    public var id: UUID
    public var name: String
    public var targetAmount: Decimal
    public var currencyCode: String
    public var deadline: Date?
    public var icon: String
    public var colorHex: String
    @Relationship(deleteRule: .cascade, inverse: \SavingsContribution.goal)
    public var contributions: [SavingsContribution] = []

    public init(id: UUID = UUID(), name: String, targetAmount: Decimal, currencyCode: String = "EUR",
                deadline: Date? = nil, icon: String = "banknote", colorHex: String = "#7AA2FF") {
        self.id = id
        self.name = name
        self.targetAmount = targetAmount
        self.currencyCode = currencyCode
        self.deadline = deadline
        self.icon = icon
        self.colorHex = colorHex
    }
}
