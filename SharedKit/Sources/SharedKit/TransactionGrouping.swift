import Foundation

public struct DayGroup<Item: DatedSigned>: Identifiable {
    public let day: Date
    public let net: Decimal
    public let items: [Item]
    public var id: Date { day }
}

public enum TransactionGrouping {
    /// Agrupa por día natural; cada grupo trae el neto del día (Σ signedAmount).
    /// Grupos ordenados por fecha desc.; ítems dentro de cada día por fecha desc.
    public static func byDay<Item: DatedSigned>(_ items: [Item], calendar: Calendar = .current) -> [DayGroup<Item>] {
        PorkySignpost.measure("GroupByDay") {
            let buckets = Dictionary(grouping: items) { calendar.startOfDay(for: $0.date) }
            return buckets.map { day, dayItems in
                let net = dayItems.reduce(Decimal(0)) { $0 + $1.signedAmount }
                return DayGroup(day: day, net: net, items: dayItems.sorted { $0.date > $1.date })
            }
            .sorted { $0.day > $1.day }
        }
    }
}
