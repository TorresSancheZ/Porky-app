import SwiftUI
import SwiftData
import SharedKit

struct CategoryEditView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let category: SharedKit.Category?

    @State private var name: String
    @State private var kind: SharedKit.CategoryKind
    @State private var icon: String
    @State private var colorHex: String
    @State private var monthlyLimit: Decimal

    init(category: SharedKit.Category?) {
        self.category = category
        _name = State(initialValue: category?.name ?? "")
        _kind = State(initialValue: category?.kind ?? .expense)
        _icon = State(initialValue: category?.icon ?? SettingsPresets.categoryIcons.first!)
        _colorHex = State(initialValue: category?.colorHex ?? SavingsPresets.colors.first!)
        _monthlyLimit = State(initialValue: category?.monthlyLimit ?? 0)
    }

    private var canSave: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SheetSectionTitle("Nombre")
                TextField("Ej. Comida", text: $name)
                    .foregroundStyle(Theme.textPrimary)
                    .padding(.horizontal, 12).padding(.vertical, 10)
                    .glassCard(cornerRadius: 12)

                SheetSectionTitle("Tipo")
                Picker("Tipo", selection: $kind) {
                    Text("Gasto").tag(SharedKit.CategoryKind.expense)
                    Text("Ingreso").tag(SharedKit.CategoryKind.income)
                }
                .pickerStyle(.segmented)

                SheetSectionTitle("Icono")
                IconGridPicker(icons: SettingsPresets.categoryIcons, selection: $icon, tint: Color(hex: colorHex))

                SheetSectionTitle("Color")
                ColorGridPicker(colors: SavingsPresets.colors, selection: $colorHex)

                if kind == .expense {
                    SheetSectionTitle("Tope mensual")
                    HStack {
                        TextField("0", value: $monthlyLimit, format: .number.precision(.fractionLength(0...2)))
                            .keyboardType(.decimalPad)
                            .foregroundStyle(Theme.textPrimary)
                        Text("€").foregroundStyle(Theme.textSecondary)
                    }
                    .padding(.horizontal, 12).padding(.vertical, 10)
                    .glassCard(cornerRadius: 12)
                    Text("Deja 0 para no poner tope. Avisa cuando te acercas o te pasas del gasto del mes.")
                        .font(.system(size: 12)).foregroundStyle(Theme.textTertiary)
                }

                SaveButton(enabled: canSave) { save() }
            }
            .padding(.horizontal, 20).padding(.bottom, 20)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .porkySheet(title: category == nil ? "Nueva categoría" : "Editar categoría")
    }

    private func save() {
        let limit: Decimal? = (kind == .expense && monthlyLimit > 0) ? monthlyLimit : nil
        if let category {
            category.name = name
            category.kind = kind
            category.icon = icon
            category.colorHex = colorHex
            category.monthlyLimit = limit
        } else {
            context.insert(SharedKit.Category(name: name, kind: kind, icon: icon,
                                              colorHex: colorHex, monthlyLimit: limit))
        }
        try? context.save()
        dismiss()
    }
}
