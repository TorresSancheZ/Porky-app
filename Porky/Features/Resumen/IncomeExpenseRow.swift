import SwiftUI

struct IncomeExpenseRow: View {
    let income: Decimal
    let expense: Decimal

    var body: some View {
        HStack(spacing: 10) {
            cell(icon: "arrow.up", tint: Theme.green, label: "Ingresos", amount: income)
            cell(icon: "arrow.down", tint: Theme.coral, label: "Gastos", amount: expense)
        }
    }

    private func cell(icon: String, tint: Color, label: String, amount: Decimal) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(tint)
                .frame(width: 26, height: 26)
                .background(tint.opacity(0.18), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                .padding(.bottom, 8)
            Text(label)
                .font(.system(size: 11.5))
                .foregroundStyle(Theme.textSecondary)
                .padding(.bottom, 2)
            AmountText(amount: amount)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(EdgeInsets(top: 14, leading: 16, bottom: 14, trailing: 16))
        .glassCard(cornerRadius: 20)
    }
}
