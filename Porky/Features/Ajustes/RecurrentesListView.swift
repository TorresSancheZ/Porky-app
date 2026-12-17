// Porky/Features/Ajustes/RecurrentesListView.swift
import SwiftUI
import SwiftData
import SharedKit

struct RecurrentesListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \SharedKit.RecurringRule.startDate) private var rules: [SharedKit.RecurringRule]

    @State private var editing: SharedKit.RecurringRule?
    @State private var creating = false

    var body: some View {
        Group {
            if rules.isEmpty {
                VStack(spacing: 12) {
                    Text("🔁").font(.system(size: 44)).accessibilityHidden(true)
                    Text("Sin recurrentes").font(.system(size: 15)).foregroundStyle(Theme.textSecondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(rules) { rule in row(rule) }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 84) }
        .navigationTitle("Recurrentes")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { creating = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $creating) { RecurringRuleFormView(rule: nil) }
        .sheet(item: $editing) { RecurringRuleFormView(rule: $0) }
    }

    @ViewBuilder
    private func row(_ rule: SharedKit.RecurringRule) -> some View {
        Button { editing = rule } label: {
            HStack(spacing: 12) {
                Image(systemName: rule.category?.icon ?? "repeat")
                    .font(.system(size: 16)).foregroundStyle(Color(hex: rule.category?.colorHex ?? "#5AD17A"))
                    .frame(width: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text(label(rule)).font(.system(size: 15)).foregroundStyle(Theme.textPrimary)
                    Text(subtitle(rule)).font(.system(size: 12)).foregroundStyle(Theme.textTertiary)
                }
                Spacer()
                AmountText(amount: rule.amount)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(rule.type == .income ? Theme.green : Theme.textSecondary)
            }
        }
        .buttonStyle(.plain)
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        .swipeActions {
            Button(role: .destructive) { delete(rule) } label: { Label("Borrar", systemImage: "trash") }
        }
    }

    private func label(_ rule: SharedKit.RecurringRule) -> String {
        if let n = rule.note, !n.isEmpty { return n }
        return rule.category?.name ?? "Recurrente"
    }

    private func subtitle(_ rule: SharedKit.RecurringRule) -> String {
        if rule.isPaused { return "Pausada" }
        let freq: String
        switch rule.frequency {
        case .monthly: freq = "Mensual"
        case .weekly: freq = "Semanal"
        case .yearly: freq = "Anual"
        }
        if let next = SharedKit.RecurringSchedule.nextOccurrence(
            startDate: rule.startDate, frequency: rule.frequency, endKind: rule.endKind,
            endDate: rule.endDate, maxOccurrences: rule.maxOccurrences, after: .now) {
            return "\(freq) · próxima \(next.formatted(date: .abbreviated, time: .omitted))"
        }
        return "\(freq) · finalizada"
    }

    private func delete(_ rule: SharedKit.RecurringRule) {
        context.delete(rule)
        try? context.save()
        Task { await RecurringNotificationScheduler.reconcile(context: context) }
    }
}
