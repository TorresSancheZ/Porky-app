import SwiftUI
import Charts
import SharedKit

struct CategorySlice: Identifiable {
    let category: SharedKit.Category
    let amount: Decimal
    let percent: Double
    var id: UUID { category.id }
}

struct CategoryDonutChart: View {
    let slices: [CategorySlice]
    let total: Decimal
    /// Acción al tocar una categoría (porción o leyenda).
    let onTap: (UUID) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Gasto por categoría")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)

            if slices.isEmpty {
                Text("Sin gastos este mes")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textTertiary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 20)
            } else {
                HStack(alignment: .center, spacing: 18) {
                    Chart(slices) { slice in
                        SectorMark(
                            angle: .value("Gasto", (slice.amount as NSDecimalNumber).doubleValue),
                            innerRadius: .ratio(0.62),
                            angularInset: 1.5
                        )
                        .foregroundStyle(Color(hex: slice.category.colorHex))
                    }
                    .frame(width: 104, height: 104)
                    .overlay {
                        VStack(spacing: 0) {
                            AmountText(amount: total)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(Theme.textPrimary)
                            Text("total")
                                .font(.system(size: 9))
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }

                    VStack(spacing: 7) {
                        ForEach(slices) { slice in
                            Button { onTap(slice.category.id) } label: {
                                HStack(spacing: 7) {
                                    RoundedRectangle(cornerRadius: 2)
                                        .fill(Color(hex: slice.category.colorHex))
                                        .frame(width: 7, height: 7)
                                    Text(slice.category.name)
                                        .font(.system(size: 12))
                                        .foregroundStyle(Theme.textPrimary)
                                    Spacer()
                                    Text(slice.percent.formatted(.percent.precision(.fractionLength(0))))
                                        .font(.system(size: 11))
                                        .foregroundStyle(Theme.textSecondary)
                                }
                            }
                            .buttonStyle(PressableScale(scale: 0.97))
                        }
                    }
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(cornerRadius: 24)
    }
}
