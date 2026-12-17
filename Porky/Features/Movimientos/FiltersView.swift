import SwiftUI
import SwiftData
import SharedKit

struct FiltersView: View {
    @Binding var filter: TransactionFilter
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \SharedKit.Category.name) private var categories: [SharedKit.Category]
    @Query(sort: \Account.name) private var accounts: [Account]
    @Query(sort: \Tag.name) private var tags: [Tag]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                SheetSectionTitle("Tipo")
                Picker("Tipo", selection: typeBinding) {
                    Text("Todos").tag(TransactionType?.none)
                    Text("Gasto").tag(TransactionType?.some(.expense))
                    Text("Ingreso").tag(TransactionType?.some(.income))
                }
                .pickerStyle(.segmented)

                menuRow("Categoría") {
                    Picker("Categoría", selection: $filter.categoryID) {
                        Text("Todas").tag(UUID?.none)
                        ForEach(categories) { Text($0.name).tag(UUID?.some($0.id)) }
                    }
                    .labelsHidden()
                    .tint(Theme.textPrimary)
                }
                menuRow("Cuenta") {
                    Picker("Cuenta", selection: $filter.accountID) {
                        Text("Todas").tag(UUID?.none)
                        ForEach(accounts) { Text($0.name).tag(UUID?.some($0.id)) }
                    }
                    .labelsHidden()
                    .tint(Theme.textPrimary)
                }
                menuRow("Tag") {
                    Picker("Tag", selection: $filter.tagID) {
                        Text("Todos").tag(UUID?.none)
                        ForEach(tags) { Text("#\($0.name)").tag(UUID?.some($0.id)) }
                    }
                    .labelsHidden()
                    .tint(Theme.textPrimary)
                }

                Button { filter = TransactionFilter() } label: {
                    Text("Limpiar filtros")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.coral)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(PressableScale())
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .scrollIndicators(.hidden)
        .porkySheet(title: "Filtros")
    }

    private func menuRow<P: View>(_ title: String, @ViewBuilder _ picker: () -> P) -> some View {
        HStack {
            Text(title).font(.system(size: 15)).foregroundStyle(Theme.textPrimary)
            Spacer()
            picker()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .glassCard(cornerRadius: 12)
    }

    private var typeBinding: Binding<TransactionType?> {
        Binding(get: { filter.type }, set: { filter.type = $0 })
    }
}
