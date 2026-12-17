// Porky/Features/Ajustes/RecurringRuleFormView.swift
import SwiftUI
import SwiftData
import SharedKit

struct RecurringRuleFormView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let rule: SharedKit.RecurringRule?

    @State private var type: SharedKit.TransactionType
    @State private var amount: AmountInput
    @State private var category: SharedKit.Category?
    @State private var account: SharedKit.Account?
    @State private var note: String
    @State private var startDate: Date
    @State private var frequency: SharedKit.RecurringFrequency
    @State private var endKind: SharedKit.RecurringEndKind
    @State private var endDate: Date
    @State private var maxOccurrences: Int
    @State private var isPaused: Bool

    @Query(sort: \SharedKit.Category.name) private var categories: [SharedKit.Category]
    @Query(sort: \SharedKit.Account.name) private var accounts: [SharedKit.Account]

    init(rule: SharedKit.RecurringRule?) {
        self.rule = rule
        _type = State(initialValue: rule?.type ?? .expense)
        _amount = State(initialValue: AmountInput(decimal: rule?.amount ?? 0))
        _category = State(initialValue: rule?.category)
        _account = State(initialValue: rule?.account)
        _note = State(initialValue: rule?.note ?? "")
        _startDate = State(initialValue: rule?.startDate ?? .now)
        _frequency = State(initialValue: rule?.frequency ?? .monthly)
        _endKind = State(initialValue: rule?.endKind ?? .never)
        _endDate = State(initialValue: rule?.endDate ?? .now)
        _maxOccurrences = State(initialValue: rule?.maxOccurrences ?? 12)
        _isPaused = State(initialValue: rule?.isPaused ?? false)
    }

    private var relevantCategories: [SharedKit.Category] {
        categories.filter { $0.kind == (type == .income ? .income : .expense) }
    }
    private var canSave: Bool { amount.cents > 0 && category != nil && account != nil }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Picker("Tipo", selection: $type) {
                    Text("Gasto").tag(SharedKit.TransactionType.expense)
                    Text("Ingreso").tag(SharedKit.TransactionType.income)
                }
                .pickerStyle(.segmented)
                .onChange(of: type) { _, _ in
                    if let c = category, c.kind != (type == .income ? .income : .expense) { category = nil }
                }

                Text("\(amount.formatted()) €")
                    .font(.system(size: 40, weight: .bold).monospacedDigit())
                    .foregroundStyle(Theme.textPrimary).frame(maxWidth: .infinity)
                AmountKeypad(input: $amount)

                SheetSectionTitle("Categoría")
                chipRow(relevantCategories.map { ($0.id, $0.name, $0.icon, $0.colorHex) },
                        selectedID: category?.id) { id in category = categories.first { $0.id == id } }

                SheetSectionTitle("Cuenta")
                chipRow(accounts.map { ($0.id, $0.name, $0.icon, $0.colorHex) },
                        selectedID: account?.id) { id in account = accounts.first { $0.id == id } }

                SheetSectionTitle("Concepto")
                TextField("Ej. Alquiler", text: $note)
                    .foregroundStyle(Theme.textPrimary)
                    .padding(.horizontal, 12).padding(.vertical, 10).glassCard(cornerRadius: 12)

                SheetSectionTitle("Frecuencia")
                Picker("Frecuencia", selection: $frequency) {
                    Text("Mensual").tag(SharedKit.RecurringFrequency.monthly)
                    Text("Semanal").tag(SharedKit.RecurringFrequency.weekly)
                    Text("Anual").tag(SharedKit.RecurringFrequency.yearly)
                }
                .pickerStyle(.segmented)

                DatePicker("Empieza", selection: $startDate, displayedComponents: .date)
                    .tint(Theme.green).foregroundStyle(Theme.textPrimary)
                    .padding(14).glassCard(cornerRadius: 16)

                SheetSectionTitle("Fin")
                Picker("Fin", selection: $endKind) {
                    Text("Sin fin").tag(SharedKit.RecurringEndKind.never)
                    Text("Hasta fecha").tag(SharedKit.RecurringEndKind.untilDate)
                    Text("N veces").tag(SharedKit.RecurringEndKind.occurrences)
                }
                .pickerStyle(.segmented)
                if endKind == .untilDate {
                    DatePicker("Hasta", selection: $endDate, displayedComponents: .date)
                        .tint(Theme.green).foregroundStyle(Theme.textPrimary)
                        .padding(14).glassCard(cornerRadius: 16)
                } else if endKind == .occurrences {
                    Stepper("Veces: \(maxOccurrences)", value: $maxOccurrences, in: 1...600)
                        .foregroundStyle(Theme.textPrimary)
                        .padding(14).glassCard(cornerRadius: 16)
                }

                Toggle("Pausada", isOn: $isPaused).tint(Theme.green).foregroundStyle(Theme.textPrimary)

                SaveButton(enabled: canSave) { save() }
            }
            .padding(.horizontal, 20).padding(.bottom, 20)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .porkySheet(title: rule == nil ? "Nueva recurrente" : "Editar recurrente")
    }

    @ViewBuilder
    private func chipRow(_ items: [(UUID, String, String, String)], selectedID: UUID?,
                         onPick: @escaping (UUID) -> Void) -> some View {
        if items.isEmpty {
            Text("Crea antes una en Ajustes.").font(.system(size: 12)).foregroundStyle(Theme.textTertiary)
        } else {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(items, id: \.0) { id, name, icon, colorHex in
                        let isSel = selectedID == id
                        let tint = Color(hex: colorHex)
                        Button { onPick(id) } label: {
                            HStack(spacing: 6) {
                                Image(systemName: icon).font(.system(size: 12))
                                Text(name).font(.system(size: 13, weight: .medium))
                            }
                            .foregroundStyle(isSel ? tint : Theme.textPrimary)
                            .padding(.horizontal, 12).padding(.vertical, 8)
                            .background(isSel ? tint.opacity(0.2) : Theme.glassFill, in: Capsule())
                            .overlay(Capsule().strokeBorder(isSel ? tint : .clear, lineWidth: 1))
                        }
                        .buttonStyle(PressableScale(scale: 0.95))
                        .accessibilityAddTraits(isSel ? [.isSelected] : [])
                    }
                }
            }
        }
    }

    private func save() {
        let target = rule ?? SharedKit.RecurringRule(amount: 0, type: type, startDate: startDate, frequency: frequency)
        target.note = note.isEmpty ? nil : note
        target.amount = amount.decimalValue
        target.type = type
        target.category = category
        target.account = account
        target.startDate = startDate
        target.frequency = frequency
        target.endKind = endKind
        target.endDate = endKind == .untilDate ? endDate : nil
        target.maxOccurrences = endKind == .occurrences ? maxOccurrences : nil
        let wasPaused = rule?.isPaused ?? false
        target.isPaused = isPaused
        if wasPaused && !isPaused { target.lastPreparedThrough = .now }   // reanudar: no rellenar el hueco
        if rule == nil { context.insert(target) }
        try? context.save()
        Task { await RecurringNotificationScheduler.reconcile(context: context) }
        dismiss()
    }
}
