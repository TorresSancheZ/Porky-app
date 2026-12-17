import SwiftUI
import SwiftData
import SharedKit

struct SavingsGoalDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let goal: SharedKit.SavingsGoal

    @State private var editing = false
    @State private var contribution: ContributionKind? // nil = sheet cerrado
    @State private var showConfetti = false
    @State private var wasReached = false

    private var sortedContributions: [SharedKit.SavingsContribution] {
        goal.contributions.sorted { $0.date > $1.date }
    }

    var body: some View {
        List {
            Section {
                VStack(spacing: 12) {
                    Image(systemName: goal.icon)
                        .font(.system(size: 40))
                        .foregroundStyle(goal.tint)
                    HStack(spacing: 4) {
                        AmountText(amount: goal.savedAmount)
                        Text("/")
                        AmountText(amount: goal.targetAmount)
                    }
                    .font(.system(size: 22, weight: .bold).monospacedDigit())
                    .foregroundStyle(Theme.textPrimary)
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Theme.trackFill)
                            Capsule().fill(goal.tint).frame(width: geo.size.width * goal.progressFraction)
                        }
                    }
                    .frame(height: 6)
                    Text(goal.progressFraction, format: .percent.precision(.fractionLength(0)))
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textSecondary)
                    if goal.isReached {
                        Text("¡Objetivo conseguido! 🎉")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(goal.tint)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(18)
                .glassCard(cornerRadius: 24)
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }

            if goal.deadline != nil, !goal.isReached, let projection = projectionText {
                Section {
                    ForEach(projection, id: \.self) { line in
                        Text(line)
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.textSecondary)
                            .listRowBackground(Color.clear)
                    }
                } header: {
                    Text("Proyección")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.textSecondary)
                }
            }

            Section {
                Button { contribution = .deposit } label: {
                    Label("Aportar", systemImage: "plus.circle.fill")
                        .foregroundStyle(Theme.green)
                }
                .listRowBackground(Color.clear)
                Button { contribution = .withdrawal } label: {
                    Label("Retirar", systemImage: "minus.circle.fill")
                        .foregroundStyle(Theme.coral)
                }
                .listRowBackground(Color.clear)
            }

            Section {
                if sortedContributions.isEmpty {
                    Text("Sin aportaciones todavía")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textTertiary)
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(sortedContributions) { contribution in
                        HStack {
                            Text(contribution.date, format: .dateTime.day().month().year())
                                .font(.system(size: 13))
                                .foregroundStyle(Theme.textSecondary)
                            Spacer()
                            AmountText(amount: contribution.amount, signed: true)
                                .font(.system(size: 13, weight: .semibold).monospacedDigit())
                                .foregroundStyle(contribution.amount >= 0 ? Theme.green : Theme.coral)
                        }
                        .listRowBackground(Color.clear)
                    }
                    .onDelete(perform: deleteContributions)
                }
            } header: {
                Text("Historial")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        // La tab bar flotante se dibuja también sobre las pantallas empujadas; reservar su
        // hueco (84pt) para que las últimas filas del historial no queden tapadas ni sin swipe.
        .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 84) }
        .navigationTitle(goal.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button { editing = true } label: { Label("Editar", systemImage: "pencil") }
                    Button(role: .destructive) { deleteGoal() } label: { Label("Borrar hucha", systemImage: "trash") }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $editing) {
            SavingsGoalFormView(goal: goal)
        }
        .sheet(item: $contribution) { kind in
            ContributionSheet(goal: goal, isWithdrawal: kind == .withdrawal)
        }
        .overlay { if showConfetti { ConfettiView() } }
        .onChange(of: goal.isReached) { _, isReached in
            if isReached && !wasReached {
                showConfetti = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { showConfetti = false }
            }
            wasReached = isReached
        }
        .onAppear { wasReached = goal.isReached }
    }

    private var projectionText: [String]? {
        guard let deadline = goal.deadline else { return nil }
        let remaining = goal.remainingAmount
        var lines: [String] = []
        if let perMonth = SavingsCalculator.monthlyAmountNeeded(
            remaining: remaining, deadline: deadline, from: .now, calendar: .current
        ) {
            let fecha = deadline.formatted(.dateTime.day().month().year())
            // La proyección es una guía, no un saldo: se muestra siempre, sin enmascarar.
            lines.append("\(MoneyFormat.string(perMonth))/mes para llegar el \(fecha)")
        }
        let contribs = goal.contributions.map { (date: $0.date, amount: $0.amount) }
        if let estimada = SavingsCalculator.estimatedCompletionDate(
            remaining: remaining, contributions: contribs, now: .now, calendar: .current
        ) {
            lines.append("A este ritmo: \(estimada.formatted(.dateTime.day().month().year()))")
        }
        return lines.isEmpty ? nil : lines
    }

    private func deleteContributions(at offsets: IndexSet) {
        for index in offsets { context.delete(sortedContributions[index]) }
        try? context.save()
    }
    private func deleteGoal() {
        context.delete(goal)
        try? context.save()
        dismiss()
    }
}

/// Tipo de movimiento de hucha; Identifiable para presentar el sheet con `item:`.
private enum ContributionKind: Identifiable {
    case deposit, withdrawal
    var id: Self { self }
}
