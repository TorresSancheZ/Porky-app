import SwiftUI
import SwiftData
import SharedKit

struct CategoriasListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \SharedKit.Category.name) private var categories: [SharedKit.Category]

    @State private var editing: SharedKit.Category?
    @State private var creating = false
    @State private var pendingDelete: SharedKit.Category?

    private var gastos: [SharedKit.Category] { categories.filter { $0.kind == .expense } }
    private var ingresos: [SharedKit.Category] { categories.filter { $0.kind == .income } }

    var body: some View {
        List {
            Section {
                ForEach(gastos) { category in row(category, showLimit: true) }
            } header: {
                Text("Gastos").font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.textSecondary)
            }
            Section {
                ForEach(ingresos) { category in row(category, showLimit: false) }
            } header: {
                Text("Ingresos").font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.textSecondary)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 84) }
        .navigationTitle("Categorías")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { creating = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $creating) { CategoryEditView(category: nil) }
        .sheet(item: $editing) { CategoryEditView(category: $0) }
        .confirmationDialog(
            "Borrar categoría",
            isPresented: Binding(get: { pendingDelete != nil }, set: { if !$0 { pendingDelete = nil } }),
            titleVisibility: .visible
        ) {
            Button("Borrar", role: .destructive) {
                if let category = pendingDelete { delete(category) }
                pendingDelete = nil
            }
            Button("Cancelar", role: .cancel) { pendingDelete = nil }
        } message: {
            if let category = pendingDelete {
                Text("\(category.transactions.count) movimientos quedarán sin categoría.")
            }
        }
    }

    @ViewBuilder
    private func row(_ category: SharedKit.Category, showLimit: Bool) -> some View {
        Button { editing = category } label: {
            HStack(spacing: 12) {
                Image(systemName: category.icon)
                    .font(.system(size: 16))
                    .foregroundStyle(Color(hex: category.colorHex))
                    .frame(width: 28)
                Text(category.name)
                    .font(.system(size: 15))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                if showLimit {
                    if let limit = category.monthlyLimit, limit > 0 {
                        HStack(spacing: 3) {
                            Text("tope").font(.system(size: 12)).foregroundStyle(Theme.textTertiary)
                            AmountText(amount: limit).font(.system(size: 12)).foregroundStyle(Theme.textSecondary)
                        }
                    } else {
                        Text("sin tope").font(.system(size: 12)).foregroundStyle(Theme.textTertiary)
                    }
                }
            }
        }
        .buttonStyle(.plain)
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        .swipeActions {
            Button(role: .destructive) { requestDelete(category) } label: {
                Label("Borrar", systemImage: "trash")
            }
        }
    }

    private func requestDelete(_ category: SharedKit.Category) {
        if category.transactions.isEmpty { delete(category) }
        else { pendingDelete = category }
    }

    private func delete(_ category: SharedKit.Category) {
        context.delete(category)
        try? context.save()
    }
}
