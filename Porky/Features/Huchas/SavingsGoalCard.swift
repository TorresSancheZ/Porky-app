import SwiftUI
import SharedKit

struct SavingsGoalCard: View {
    let goal: SharedKit.SavingsGoal

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: goal.icon)
                    .font(.system(size: 15))
                    .foregroundStyle(goal.tint)
                    .frame(width: 24)
                Text(goal.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Text(goal.progressFraction, format: .percent.precision(.fractionLength(0)))
                    .font(.system(size: 13, weight: .semibold).monospacedDigit())
                    .foregroundStyle(Theme.textSecondary)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.trackFill)
                    Capsule().fill(goal.tint).frame(width: geo.size.width * goal.progressFraction)
                }
            }
            .frame(height: 6)
            HStack {
                HStack(spacing: 3) {
                    AmountText(amount: goal.savedAmount)
                    Text("/")
                    AmountText(amount: goal.targetAmount)
                }
                .font(.system(size: 12))
                .foregroundStyle(Theme.textSecondary)
                Spacer()
                if goal.isReached {
                    Text("¡Conseguida! 🎉")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(goal.tint)
                } else {
                    HStack(spacing: 3) {
                        Text("faltan").font(.system(size: 12)).foregroundStyle(Theme.textSecondary)
                        AmountText(amount: goal.remainingAmount)
                            .font(.system(size: 12)).foregroundStyle(Theme.textSecondary)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(cornerRadius: 22)
    }
}
