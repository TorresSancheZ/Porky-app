import SwiftUI
import SharedKit

struct HuchasPreview: View {
    @Environment(AppState.self) private var appState
    let goals: [SharedKit.SavingsGoal]

    var body: some View {
        if !goals.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Huchas")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    Spacer()
                    Button {
                        withAnimation(.easeInOut(duration: 0.3)) { appState.selectedTab = .huchas }
                    } label: {
                        Text("Ver todas")
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.green)
                    }
                    .buttonStyle(PressableScale(scale: 0.95))
                }
                HStack(spacing: 10) {
                    ForEach(goals.prefix(2)) { goal in
                        SavingsMiniCard(goal: goal)
                    }
                    if goals.count == 1 {
                        Color.clear.frame(maxWidth: .infinity)   // mantiene 1 columna a la izquierda
                    }
                }
            }
        }
    }
}

struct SavingsMiniCard: View {
    let goal: SharedKit.SavingsGoal

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: goal.icon)
                    .font(.system(size: 12))
                    .foregroundStyle(goal.tint)
                Text(goal.name)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.trackFill)
                    Capsule().fill(goal.tint).frame(width: geo.size.width * goal.progressFraction)
                }
            }
            .frame(height: 6)
            if goal.isReached {
                Text("¡Conseguida! 🎉")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(goal.tint)
            } else {
                HStack(spacing: 3) {
                    Text("faltan").font(.system(size: 11)).foregroundStyle(Theme.textSecondary)
                    AmountText(amount: goal.remainingAmount)
                        .font(.system(size: 11)).foregroundStyle(Theme.textSecondary)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(cornerRadius: 22)
    }
}
