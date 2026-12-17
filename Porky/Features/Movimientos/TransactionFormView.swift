import SwiftUI
import SwiftData
import SharedKit
import VisionKit

struct TransactionFormView: View {
    let transaction: SharedKit.Transaction?
    var prefill: TransactionDraft? = nil
    var onSaved: (() -> Void)? = nil

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var type: SharedKit.TransactionType = .expense
    @State private var amount = AmountInput()
    @State private var category: SharedKit.Category?
    @State private var account: SharedKit.Account?
    @State private var date = Date.now
    @State private var note = ""
    @State private var tags: [SharedKit.Tag] = []
    @State private var receiptData: Data?

    @State private var showingTags = false
    @State private var showingDeleteConfirm = false
    @State private var showingScanner = false
    @State private var scanning = false
    @State private var scanTask: Task<Void, Never>?

    private var canSave: Bool { amount.cents > 0 && category != nil && account != nil }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if transaction == nil, VNDocumentCameraViewController.isSupported {
                    Button { showingScanner = true } label: {
                        HStack(spacing: 8) {
                            if scanning { ProgressView().tint(Theme.bg) }
                            else { Image(systemName: "doc.viewfinder") }
                            Text(scanning ? "Leyendo ticket…" : "Escanear ticket")
                        }
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.bg)
                        .frame(maxWidth: .infinity, minHeight: 46)
                        .background(Theme.green, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(PressableScale())
                    .disabled(scanning)
                }

                Picker("Tipo", selection: $type) {
                    Text("Gasto").tag(SharedKit.TransactionType.expense)
                    Text("Ingreso").tag(SharedKit.TransactionType.income)
                }
                .pickerStyle(.segmented)
                .onChange(of: type) { _, newType in
                    let neededKind: SharedKit.CategoryKind = newType == .income ? .income : .expense
                    if let current = category, current.kind != neededKind { category = nil }
                }

                Text("\(amount.formatted()) €")
                    .font(.system(size: 40, weight: .bold).monospacedDigit())
                    .foregroundStyle(Theme.textPrimary)
                    .frame(maxWidth: .infinity)

                AmountKeypad(input: $amount)

                CategorySelector(kind: type == .income ? .income : .expense, selection: $category)
                AccountSelector(selection: $account)

                TextField("Nota", text: $note)
                    .foregroundStyle(Theme.textPrimary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .glassCard(cornerRadius: 12)

                VStack(spacing: 8) {
                    DatePicker("Fecha", selection: $date, displayedComponents: .date)
                        .tint(Theme.green)
                        .foregroundStyle(Theme.textPrimary)
                    Hairline()
                    Button { showingTags = true } label: {
                        secondaryRow("Tags", value: tags.isEmpty ? nil : tags.map { "#\($0.name)" }.joined(separator: " "))
                    }
                    .buttonStyle(.plain)
                    Hairline()
                    ReceiptPicker(imageData: $receiptData)
                }
                .padding(14)
                .glassCard(cornerRadius: 16)

                SaveButton(enabled: canSave) { save() }

                if transaction != nil {
                    Button { showingDeleteConfirm = true } label: {
                        Text("Eliminar movimiento")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Theme.coral)
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(PressableScale())
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .porkySheet(title: transaction == nil ? "Nuevo movimiento" : "Editar movimiento")
        .sheet(isPresented: $showingTags) { TagEditorView(selection: $tags) }
        .confirmationDialog("¿Eliminar este movimiento?", isPresented: $showingDeleteConfirm, titleVisibility: .visible) {
            Button("Eliminar", role: .destructive) { deleteTransaction() }
            Button("Cancelar", role: .cancel) {}
        }
        .onAppear(perform: loadInitial)
        .onDisappear { scanTask?.cancel() }
        .fullScreenCover(isPresented: $showingScanner) {
            DocumentScanner { image in
                showingScanner = false
                handleScan(image)
            }
            .ignoresSafeArea()
        }
    }

    private func secondaryRow(_ title: String, value: String?) -> some View {
        HStack {
            Text(title).foregroundStyle(Theme.textPrimary)
            Spacer()
            Text(value ?? "Elegir").foregroundStyle(value == nil ? Theme.textTertiary : Theme.textSecondary)
        }
        .contentShape(Rectangle())
    }

    private func loadInitial() {
        guard amount.cents == 0 else { return }
        if let transaction {
            type = transaction.type
            amount = AmountInput(decimal: transaction.amount)
            category = transaction.category
            account = transaction.account
            date = transaction.date
            note = transaction.note ?? ""
            tags = transaction.tags
            receiptData = transaction.receiptImageData
        } else if let prefill {
            type = prefill.type
            amount = AmountInput(decimal: prefill.amount)
            category = prefill.category
            account = prefill.account
            date = prefill.date
            note = prefill.note ?? ""
        }
    }

    private func save() {
        let target = transaction ?? SharedKit.Transaction(amount: 0, type: type)
        target.amount = amount.decimalValue
        target.type = type
        target.category = category
        target.account = account
        target.date = date
        target.note = note.isEmpty ? nil : note
        target.tags = tags
        target.receiptImageData = receiptData
        if transaction == nil { context.insert(target) }
        try? context.save()
        onSaved?()
        dismiss()
    }

    private func deleteTransaction() {
        guard let transaction else { return }
        context.delete(transaction)
        try? context.save()
        dismiss()
    }

    private func handleScan(_ image: UIImage?) {
        guard let image else { return }
        scanning = true
        scanTask = Task {
            let lines = await ReceiptOCR.recognizeLines(in: image)
            if Task.isCancelled { return }
            let scan = ReceiptParser.parse(lines: lines)
            apply(scan)
            receiptData = image.jpegData(compressionQuality: 0.8)
            scanning = false
        }
    }

    private func apply(_ scan: ReceiptScan) {
        if let a = scan.amount { amount = AmountInput(decimal: a) }
        if let d = scan.date { date = d }
        if let m = scan.merchant, note.isEmpty { note = m }
    }
}

// MARK: - Selectores inline (chips)

private struct CategorySelector: View {
    let kind: SharedKit.CategoryKind
    @Binding var selection: SharedKit.Category?
    @Environment(AppState.self) private var appState
    @Query private var categories: [SharedKit.Category]
    @Query private var monthTransactions: [SharedKit.Transaction]

    init(kind: SharedKit.CategoryKind, selection: Binding<SharedKit.Category?>) {
        self.kind = kind
        self._selection = selection
        let raw = kind.rawValue
        _categories = Query(filter: #Predicate<SharedKit.Category> { $0.kindRaw == raw },
                            sort: \SharedKit.Category.name)
        let cal = Calendar.current
        let monthStart = cal.dateInterval(of: .month, for: .now)?.start ?? .now
        let monthEnd = cal.date(byAdding: .month, value: 1, to: monthStart) ?? .now
        _monthTransactions = Query(filter: #Predicate<SharedKit.Transaction> { $0.date >= monthStart && $0.date < monthEnd })
    }

    private var spentByCategory: [UUID: Decimal] {
        FinanceCalculator.totalExpensesByCategory(monthTransactions.map(\.snapshot))
    }

    private func budgetHint(for category: SharedKit.Category) -> (text: String, color: Color)? {
        guard kind == .expense, let limit = category.monthlyLimit, limit > 0 else { return nil }
        let progress = BudgetProgress(categoryID: category.id, limit: limit,
                                      spent: spentByCategory[category.id] ?? 0)
        let color: Color
        switch progress.state {
        case .ok: color = Theme.textSecondary
        case .warning: color = Theme.amber
        case .over: color = Theme.coral
        }
        let text = progress.remaining > 0
            ? "Quedan \(MoneyFormat.string(progress.remaining, hidden: appState.amountsHidden))"
            : "Sin margen"
        return (text, color)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if categories.isEmpty {
                Text("No hay categorías de este tipo. Créala en Ajustes.")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(categories) { category in chip(category) }
                    }
                }
            }
            if let selected = selection, let hint = budgetHint(for: selected) {
                Text(hint.text).font(.system(size: 12)).foregroundStyle(hint.color)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func chip(_ category: SharedKit.Category) -> some View {
        let isSel = selection?.id == category.id
        let tint = Color(hex: category.colorHex)
        return Button { selection = category } label: {
            HStack(spacing: 6) {
                Image(systemName: category.icon).font(.system(size: 12))
                Text(category.name).font(.system(size: 13, weight: .medium))
            }
            .foregroundStyle(isSel ? tint : Theme.textPrimary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSel ? tint.opacity(0.2) : Theme.glassFill, in: Capsule())
            .overlay(Capsule().strokeBorder(isSel ? tint : Color.clear, lineWidth: 1))
        }
        .buttonStyle(PressableScale(scale: 0.95))
        .accessibilityAddTraits(isSel ? [.isSelected] : [])
    }
}

private struct AccountSelector: View {
    @Binding var selection: SharedKit.Account?
    @Query(sort: \SharedKit.Account.name) private var accounts: [SharedKit.Account]

    var body: some View {
        Group {
            if accounts.isEmpty {
                Text("No hay cuentas. Créala en Ajustes.")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(accounts) { account in chip(account) }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func chip(_ account: SharedKit.Account) -> some View {
        let isSel = selection?.id == account.id
        let tint = Color(hex: account.colorHex)
        return Button { selection = account } label: {
            HStack(spacing: 6) {
                Image(systemName: account.icon).font(.system(size: 12))
                Text(account.name).font(.system(size: 13, weight: .medium))
            }
            .foregroundStyle(isSel ? tint : Theme.textPrimary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSel ? tint.opacity(0.2) : Theme.glassFill, in: Capsule())
            .overlay(Capsule().strokeBorder(isSel ? tint : Color.clear, lineWidth: 1))
        }
        .buttonStyle(PressableScale(scale: 0.95))
        .accessibilityAddTraits(isSel ? [.isSelected] : [])
    }
}
