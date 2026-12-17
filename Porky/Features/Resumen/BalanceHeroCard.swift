import SwiftUI

struct BalanceHeroCard: View {
    let balance: Decimal
    let changePercent: Double?   // gasto del mes vs mes anterior: >0 = "más" → coral (gastas más); <0 = "menos" → verde (gastas menos)
    let series: [Decimal]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Balance del mes")
                .font(.system(size: 13))
                .foregroundStyle(Theme.textSecondary)
                .padding(.bottom, 6)

            AmountText(amount: balance)
                .font(.system(size: 38, weight: .bold))
                .foregroundStyle(balance >= 0 ? Theme.textPrimary : Theme.coral)
                .padding(.bottom, 10)

            HStack(spacing: 8) {
                if let change = changePercent {
                    let esMas = change > 0   // gastas más → coral (malo); gastas menos → verde (bueno)
                    Text(deltaText(change))
                        .font(.system(size: 12, weight: .semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .padding(.vertical, 4)
                        .padding(.horizontal, 9)
                        .background((esMas ? Theme.coral : Theme.green).opacity(0.18), in: Capsule())
                        .foregroundStyle(esMas ? Theme.coral : Theme.green)
                        .layoutPriority(1)
                }
                if series.count > 1 { MonthlySparkline(values: series) }
                Spacer()
            }
        }
        .padding(EdgeInsets(top: 22, leading: 20, bottom: 22, trailing: 20))
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(cornerRadius: 28, hero: true)
    }

    private func deltaText(_ change: Double) -> String {
        let pct = abs(change).formatted(.percent.precision(.fractionLength(0)))
        return change < 0 ? "Gastas un \(pct) menos que el mes anterior" : "Gastas un \(pct) más que el mes anterior"
    }
}
