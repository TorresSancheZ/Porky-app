import SwiftUI
import SharedKit

/// Cálculos de progreso de una hucha, compartidos por sus tarjetas (`SavingsMiniCard`,
/// `SavingsGoalCard`) y el detalle. Envuelven `SavingsCalculator` para no repetir el
/// mismo boilerplate en cada vista.
extension SharedKit.SavingsGoal {
    var savedAmount: Decimal { SavingsCalculator.savedAmount(contributions.map(\.amount)) }
    var progressFraction: Double { SavingsCalculator.progress(target: targetAmount, saved: savedAmount) }
    var isReached: Bool { SavingsCalculator.isReached(target: targetAmount, saved: savedAmount) }
    var remainingAmount: Decimal { SavingsCalculator.remaining(target: targetAmount, saved: savedAmount) }
    var tint: Color { Color(hex: colorHex) }
}
