// Porky/Features/Movimientos/PendingRecurrenceSection.swift
import SwiftUI
import SwiftData
import SharedKit

struct PendingRecurrenceSection: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \SharedKit.PendingRecurrence.dueDate) private var pendings: [SharedKit.PendingRecurrence]
    let onConfirm: (SharedKit.PendingRecurrence) -> Void

    var body: some View {
        if !pendings.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text("Por confirmar (\(pendings.count))")
                    .font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.textSecondary)
                ForEach(pendings) { p in
                    HStack(spacing: 12) {
                        Button { onConfirm(p) } label: {
                            HStack(spacing: 12) {
                                Image(systemName: p.category?.icon ?? "repeat")
                                    .font(.system(size: 15))
                                    .foregroundStyle(Color(hex: p.category?.colorHex ?? "#5AD17A"))
                                    .frame(width: 26)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(p.note?.isEmpty == false ? p.note! : (p.category?.name ?? "Recurrente"))
                                        .font(.system(size: 14)).foregroundStyle(Theme.textPrimary)
                                    Text(p.dueDate.formatted(date: .abbreviated, time: .omitted))
                                        .font(.system(size: 11)).foregroundStyle(Theme.textTertiary)
                                }
                                Spacer()
                                AmountText(amount: p.amount)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(p.type == .income ? Theme.green : Theme.textPrimary)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(PressableScale(scale: 0.98))
                        Button { dismiss(p) } label: {
                            Image(systemName: "xmark").font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(Theme.textSecondary)
                                .frame(width: 28, height: 28).background(Theme.glassFill, in: Circle())
                        }
                        .buttonStyle(PressableScale(scale: 0.9))
                        .accessibilityLabel("Descartar")
                    }
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard(cornerRadius: 18)
        }
    }

    private func dismiss(_ p: SharedKit.PendingRecurrence) {
        context.delete(p)
        try? context.save()
    }
}
