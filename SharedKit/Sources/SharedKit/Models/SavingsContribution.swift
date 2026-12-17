import Foundation
import SwiftData

@Model
public final class SavingsContribution {
    public var id: UUID
    public var amount: Decimal
    public var date: Date
    public var goal: SavingsGoal?

    public init(id: UUID = UUID(), amount: Decimal, date: Date = .now, goal: SavingsGoal? = nil) {
        self.id = id
        self.amount = amount
        self.date = date
        self.goal = goal
    }
}
