import SwiftUI
import SwiftData
import SharedKit

struct CuentasListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \SharedKit.Account.name) private var accounts: [SharedKit.Account]

    @State private var editing: SharedKit.Account?
    @State private var creating = false
    @State private var pendingDelete: SharedKit.Account?

    var body: some View {
        List {
            ForEach(accounts) { account in
                Button { editing = account } label: {
                    HStack(spacing: 12) {
                        Image(systemName: account.icon)
                            .font(.system(size: 16))
                            .foregroundStyle(Color(hex: account.colorHex))
                            .frame(width: 28)
                        Text(account.name)
                            .font(.system(size: 15))
                            .foregroundStyle(Theme.textPrimary)
                        Spacer()
                        AmountText(amount: FinanceCalculator.currentBalance(
                            initialBalance: account.initialBalance,
                            transactions: account.transactions.map(\.snapshot)))
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
                .buttonStyle(.plain)
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .swipeActions {
                    Button(role: .destructive) { requestDelete(account) } label: {
                        Label("Borrar", systemImage: "trash")
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 84) }
        .navigationTitle("Cuentas")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { creating = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $creating) { AccountEditView(account: nil) }
        .sheet(item: $editing) { AccountEditView(account: $0) }
        .confirmationDialog(
            "Borrar cuenta",
            isPresented: Binding(get: { pendingDelete != nil }, set: { if !$0 { pendingDelete = nil } }),
            titleVisibility: .visible
        ) {
            Button("Borrar", role: .destructive) {
                if let account = pendingDelete { delete(account) }
                pendingDelete = nil
            }
            Button("Cancelar", role: .cancel) { pendingDelete = nil }
        } message: {
            if let account = pendingDelete {
                Text("\(account.transactions.count) movimientos quedarán sin cuenta.")
            }
        }
    }

    private func requestDelete(_ account: SharedKit.Account) {
        if account.transactions.isEmpty { delete(account) }
        else { pendingDelete = account }
    }

    private func delete(_ account: SharedKit.Account) {
        context.delete(account)
        try? context.save()
    }
}
