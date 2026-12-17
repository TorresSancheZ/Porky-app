import SwiftUI
import SwiftData
import SharedKit

struct ContributionSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let goal: SharedKit.SavingsGoal
    let isWithdrawal: Bool

    @State private var amount = AmountInput()
    @State private var date = Date.now

    private var canSave: Bool { amount.decimalValue > 0 }
    private var tint: Color { isWithdrawal ? Theme.coral : Theme.green }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("\(isWithdrawal ? "−" : "+")\(amount.formatted()) €")
                    .font(.system(size: 40, weight: .bold).monospacedDigit())
                    .foregroundStyle(tint)
                    .frame(maxWidth: .infinity)

                AmountKeypad(input: $amount)

                DatePicker("Fecha", selection: $date, displayedComponents: .date)
                    .tint(Theme.green)
                    .foregroundStyle(Theme.textPrimary)
                    .padding(14)
                    .glassCard(cornerRadius: 16)

                SaveButton(enabled: canSave) { save() }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .scrollIndicators(.hidden)
        .porkySheet(title: isWithdrawal ? "Retirar de \(goal.name)" : "Aportar a \(goal.name)")
    }

    private func save() {
        let value = isWithdrawal ? -amount.decimalValue : amount.decimalValue
        let contribution = SharedKit.SavingsContribution(amount: value, date: date, goal: goal)
        context.insert(contribution)
        try? context.save()
        dismiss()
    }
}
