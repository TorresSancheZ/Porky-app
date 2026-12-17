import SwiftUI
import SharedKit

struct AntSpendingSection: View {
    let items: [AntSpending]
    let categoriesByID: [UUID: SharedKit.Category]
    @Environment(AppState.self) private var appState

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Gastos hormiga")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.textSecondary)
            ForEach(items) { item in
                if let category = categoriesByID[item.categoryID] {
                    row(item: item, category: category)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func row(item: AntSpending, category: SharedKit.Category) -> some View {
        let tint = Color(hex: category.colorHex)
        return HStack(spacing: 10) {
            Image(systemName: category.icon)
                .font(.system(size: 14))
                .foregroundStyle(tint)
                .frame(width: 24)
            Text(category.name)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Theme.textPrimary)
            Spacer()
            Text("\(item.count) compras · \(MoneyFormat.string(item.total, hidden: appState.amountsHidden))")
                .font(.system(size: 13))
                .foregroundStyle(Theme.textSecondary)
        }
        .padding(12)
        .glassCard(cornerRadius: 14)
    }
}
