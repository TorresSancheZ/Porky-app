import SwiftUI
import SwiftData
import SharedKit

struct SavingsGoalFormView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let goal: SharedKit.SavingsGoal?

    @State private var name: String
    @State private var amount: AmountInput
    @State private var hasDeadline: Bool
    @State private var deadline: Date
    @State private var icon: String
    @State private var colorHex: String

    init(goal: SharedKit.SavingsGoal?) {
        self.goal = goal
        _name = State(initialValue: goal?.name ?? "")
        _amount = State(initialValue: AmountInput(decimal: goal?.targetAmount ?? 0))
        _hasDeadline = State(initialValue: goal?.deadline != nil)
        _deadline = State(initialValue: goal?.deadline ?? .now)
        _icon = State(initialValue: goal?.icon ?? SavingsPresets.icons.first!)
        _colorHex = State(initialValue: goal?.colorHex ?? SavingsPresets.colors.first!)
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && amount.decimalValue > 0
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SheetSectionTitle("Nombre")
                TextField("Ej. Viaje a Japón", text: $name)
                    .foregroundStyle(Theme.textPrimary)
                    .padding(.horizontal, 12).padding(.vertical, 10)
                    .glassCard(cornerRadius: 12)

                SheetSectionTitle("Meta")
                Text("\(amount.formatted()) €")
                    .font(.system(size: 40, weight: .bold).monospacedDigit())
                    .foregroundStyle(Theme.textPrimary)
                    .frame(maxWidth: .infinity)
                AmountKeypad(input: $amount)

                VStack(spacing: 8) {
                    Toggle("Con fecha límite", isOn: $hasDeadline).tint(Theme.green)
                    if hasDeadline {
                        DatePicker("Fecha", selection: $deadline, displayedComponents: .date).tint(Theme.green)
                    }
                }
                .foregroundStyle(Theme.textPrimary)
                .padding(14).glassCard(cornerRadius: 16)

                SheetSectionTitle("Icono")
                IconGridPicker(icons: SavingsPresets.icons, selection: $icon, tint: Color(hex: colorHex))

                SheetSectionTitle("Color")
                ColorGridPicker(colors: SavingsPresets.colors, selection: $colorHex)

                SaveButton(enabled: canSave) { save() }
            }
            .padding(.horizontal, 20).padding(.bottom, 20)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .porkySheet(title: goal == nil ? "Nueva hucha" : "Editar hucha")
    }

    private func save() {
        let target = amount.decimalValue
        let chosenDeadline = hasDeadline ? deadline : nil
        if let goal {
            goal.name = name
            goal.targetAmount = target
            goal.deadline = chosenDeadline
            goal.icon = icon
            goal.colorHex = colorHex
        } else {
            context.insert(SharedKit.SavingsGoal(
                name: name, targetAmount: target, deadline: chosenDeadline, icon: icon, colorHex: colorHex
            ))
        }
        try? context.save()
        dismiss()
    }
}
