import SwiftUI
import SwiftData
import SharedKit

struct AccountEditView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let account: SharedKit.Account?

    @State private var name: String
    @State private var type: SharedKit.AccountType
    @State private var balance: AmountInput
    @State private var icon: String
    @State private var colorHex: String

    private let originalBalance: Decimal

    init(account: SharedKit.Account?) {
        self.account = account
        _name = State(initialValue: account?.name ?? "")
        _type = State(initialValue: account?.type ?? .cash)
        _balance = State(initialValue: AmountInput(decimal: account?.initialBalance ?? 0))
        self.originalBalance = account?.initialBalance ?? 0
        _icon = State(initialValue: account?.icon ?? SettingsPresets.accountIcons.first!)
        _colorHex = State(initialValue: account?.colorHex ?? SavingsPresets.colors.first!)
    }

    private var canSave: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SheetSectionTitle("Nombre")
                TextField("Ej. Cuenta principal", text: $name)
                    .foregroundStyle(Theme.textPrimary)
                    .padding(.horizontal, 12).padding(.vertical, 10)
                    .glassCard(cornerRadius: 12)

                SheetSectionTitle("Tipo")
                Picker("Tipo", selection: $type) {
                    Text("Efectivo").tag(SharedKit.AccountType.cash)
                    Text("Banco").tag(SharedKit.AccountType.bank)
                    Text("Tarjeta").tag(SharedKit.AccountType.card)
                }
                .pickerStyle(.segmented)

                SheetSectionTitle("Saldo inicial")
                Text("\(balance.formatted()) €")
                    .font(.system(size: 40, weight: .bold).monospacedDigit())
                    .foregroundStyle(Theme.textPrimary)
                    .frame(maxWidth: .infinity)
                AmountKeypad(input: $balance)

                SheetSectionTitle("Icono")
                IconGridPicker(icons: SettingsPresets.accountIcons, selection: $icon, tint: Color(hex: colorHex))

                SheetSectionTitle("Color")
                ColorGridPicker(colors: SavingsPresets.colors, selection: $colorHex)

                SaveButton(enabled: canSave) { save() }
            }
            .padding(.horizontal, 20).padding(.bottom, 20)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .porkySheet(title: account == nil ? "Nueva cuenta" : "Editar cuenta")
    }

    private func save() {
        // v1 solo permite introducir saldos ≥ 0 (el teclado no tiene signo). Si el usuario
        // no tocó el importe, preservamos el saldo original tal cual —incluido un negativo
        // preexistente— en vez de machacarlo con el valor recortado a 0 por AmountInput.
        let initial: Decimal = balance.decimalValue == AmountInput(decimal: originalBalance).decimalValue
            ? originalBalance
            : balance.decimalValue
        if let account {
            account.name = name
            account.type = type
            account.initialBalance = initial
            account.icon = icon
            account.colorHex = colorHex
        } else {
            context.insert(SharedKit.Account(name: name, type: type, initialBalance: initial, icon: icon, colorHex: colorHex))
        }
        try? context.save()
        dismiss()
    }
}
