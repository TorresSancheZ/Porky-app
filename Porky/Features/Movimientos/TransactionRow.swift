import SwiftUI
import SharedKit

struct TransactionRow: View {
    let transaction: SharedKit.Transaction

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: transaction.category?.icon ?? "questionmark.circle")
                .font(.system(size: 16))
                .frame(width: 34, height: 34)
                .background(Color(hex: transaction.category?.colorHex).opacity(0.18))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .foregroundStyle(Color(hex: transaction.category?.colorHex))

            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.category?.name ?? "Sin categoría")
                    .font(.system(size: 13.5))
                    .foregroundStyle(Theme.textPrimary)
                if let detail = subtitle {
                    Text(detail)
                        .font(.system(size: 11.5))
                        .foregroundStyle(Theme.textSecondary)
                }
                if !transaction.tags.isEmpty {
                    Text(transaction.tags.map { "#\($0.name)" }.joined(separator: " "))
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.green)
                }
            }

            Spacer()

            AmountText(amount: transaction.type == .income ? transaction.amount : -transaction.amount, signed: true)
                .font(.system(size: 13.5, weight: .semibold))
                .foregroundStyle(transaction.type == .income ? Theme.green : Theme.coral)
        }
        .padding(.vertical, 4)
    }

    private var subtitle: String? {
        var parts: [String] = []
        if let note = transaction.note, !note.isEmpty { parts.append(note) }
        if let account = transaction.account?.name { parts.append(account) }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }
}
