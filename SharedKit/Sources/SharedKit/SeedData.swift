import Foundation

public enum SeedData {
    public struct CategorySpec: Sendable {
        public let name: String
        public let kind: CategoryKind
        public let icon: String
        public let colorHex: String
    }
    public struct AccountSpec: Sendable {
        public let name: String
        public let type: AccountType
        public let icon: String
        public let colorHex: String
    }

    public static let categories: [CategorySpec] = [
        .init(name: "Comida", kind: .expense, icon: "fork.knife", colorHex: "#E06C75"),
        .init(name: "Transporte", kind: .expense, icon: "car.fill", colorHex: "#F2A65A"),
        .init(name: "Ocio", kind: .expense, icon: "gamecontroller.fill", colorHex: "#7AA2FF"),
        .init(name: "Hogar", kind: .expense, icon: "house.fill", colorHex: "#9A7AFF"),
        .init(name: "Salud", kind: .expense, icon: "cross.case.fill", colorHex: "#5AD1B0"),
        .init(name: "Compras", kind: .expense, icon: "bag.fill", colorHex: "#E0A75A"),
        .init(name: "Nómina", kind: .income, icon: "briefcase.fill", colorHex: "#5AD17A"),
        .init(name: "Otros ingresos", kind: .income, icon: "plus.circle.fill", colorHex: "#5AD17A"),
    ]

    public static let accounts: [AccountSpec] = [
        .init(name: "Efectivo", type: .cash, icon: "banknote.fill", colorHex: "#5AD17A"),
    ]
}
