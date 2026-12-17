import SwiftUI
import SharedKit

/// Progreso gastado/tope de cada categoría con tope (mes navegado), en tarjeta glass.
/// No se muestra si no hay ninguna categoría con tope.
struct BudgetSection: View {
    let progresses: [BudgetProgress]
    let categoriesByID: [UUID: SharedKit.Category]
    let onTap: (UUID) -> Void

    var body: some View {
        if !progresses.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text("Presupuestos")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                VStack(spacing: 14) {
                    ForEach(progresses) { progress in
                        if let category = categoriesByID[progress.categoryID] {
                            Button { onTap(progress.categoryID) } label: {
                                BudgetRow(progress: progress, category: category)
                            }
                            .buttonStyle(PressableScale(scale: 0.98))
                        }
                    }
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard(cornerRadius: 24)
        }
    }
}

private struct BudgetRow: View {
    let progress: BudgetProgress
    let category: SharedKit.Category

    private var tint: Color {
        switch progress.state {
        case .ok: Theme.green
        case .warning: Theme.amber
        case .over: Theme.coral
        }
    }

    var body: some View {
        VStack(spacing: 6) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: category.icon)
                        .font(.system(size: 12))
                        .foregroundStyle(Color(hex: category.colorHex))
                    Text(category.name)
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textPrimary)
                }
                Spacer()
                HStack(spacing: 2) {
                    AmountText(amount: progress.spent)
                    Text("/")
                    AmountText(amount: progress.limit)
                }
                .font(.system(size: 12))
                .foregroundStyle(Theme.textSecondary)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.trackFill)
                    Capsule().fill(tint).frame(width: geo.size.width * min(progress.fraction, 1.0))
                }
            }
            .frame(height: 5)
        }
    }
}
