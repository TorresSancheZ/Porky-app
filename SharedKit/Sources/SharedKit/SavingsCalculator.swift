import Foundation

public enum SavingsCalculator {
    /// Total ahorrado: suma con signo de las aportaciones (aporte +, retirada −).
    public static func savedAmount(_ contributions: [Decimal]) -> Decimal {
        contributions.reduce(0, +)
    }

    /// Progreso ahorrado/meta limitado a 0...1. Devuelve 0 si la meta no es positiva.
    public static func progress(target: Decimal, saved: Decimal) -> Double {
        guard target > 0 else { return 0 }
        let ratio = (saved as NSDecimalNumber).doubleValue / (target as NSDecimalNumber).doubleValue
        return min(max(ratio, 0), 1)
    }

    /// Lo que falta para la meta. Nunca negativo.
    public static func remaining(target: Decimal, saved: Decimal) -> Decimal {
        max(0, target - saved)
    }

    /// ¿Alcanzada la meta? Requiere meta positiva.
    public static func isReached(target: Decimal, saved: Decimal) -> Bool {
        target > 0 && saved >= target
    }
}

extension SavingsCalculator {
    /// Importe a aportar por mes para llegar a la meta antes del deadline.
    /// nil si ya está conseguida (remaining<=0) o el plazo venció (deadline<=now).
    /// El divisor de meses es al menos 1 (último mes).
    public static func monthlyAmountNeeded(remaining: Decimal, deadline: Date, from now: Date, calendar: Calendar) -> Decimal? {
        guard remaining > 0, deadline > now else { return nil }
        let months = calendar.dateComponents([.month], from: now, to: deadline).month ?? 0
        return remaining / Decimal(max(1, months))
    }

    /// Fecha estimada de fin al ritmo medio diario observado desde la primera
    /// aportación hasta `now`. nil si no hay historial, ya está conseguida, o el
    /// ritmo neto no es positivo (no se llegaría nunca).
    public static func estimatedCompletionDate(
        remaining: Decimal,
        contributions: [(date: Date, amount: Decimal)],
        now: Date,
        calendar: Calendar
    ) -> Date? {
        guard remaining > 0 else { return nil }
        guard let first = contributions.map(\.date).min() else { return nil }
        let saved = contributions.reduce(Decimal(0)) { $0 + $1.amount }
        guard saved > 0 else { return nil }
        let elapsedDays = max(1, calendar.dateComponents([.day], from: first, to: now).day ?? 0)
        let perDay = (saved as NSDecimalNumber).doubleValue / Double(elapsedDays)
        guard perDay > 0 else { return nil }
        let daysNeeded = (remaining as NSDecimalNumber).doubleValue / perDay
        return calendar.date(byAdding: .day, value: Int(daysNeeded.rounded(.up)), to: now)
    }
}
