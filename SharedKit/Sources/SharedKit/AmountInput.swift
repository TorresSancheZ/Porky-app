import Foundation

/// Entrada de importe estilo cajero: cada dígito entra por la derecha y los
/// dos últimos son los céntimos. Robusto para dinero (sin floats).
public struct AmountInput: Equatable, Sendable {
    public private(set) var cents: Int

    /// Tope ~1.000.000,00 € aplicado SOLO al teclear (`append`), como guard de la
    /// entrada del usuario. Los inicializadores son fieles al valor recibido a
    /// propósito: cargar un importe ya guardado nunca debe truncarse.
    private static let maxCents = 99_999_999

    public init(cents: Int = 0) { self.cents = max(0, cents) }

    public init(decimal: Decimal) {
        let scaled = NSDecimalNumber(decimal: decimal * 100).rounding(accordingToBehavior: nil)
        self.cents = max(0, scaled.intValue)
    }

    public var decimalValue: Decimal { Decimal(cents) / 100 }

    public mutating func append(digit: Int) {
        guard (0...9).contains(digit) else { return }
        let next = cents * 10 + digit
        guard next <= Self.maxCents else { return }
        cents = next
    }

    public mutating func deleteLast() { cents /= 10 }

    public mutating func clear() { cents = 0 }

    /// Texto del número (sin símbolo de moneda) con 2 decimales en la locale dada.
    public func formatted(locale: Locale = .current) -> String {
        decimalValue.formatted(.number.precision(.fractionLength(2)).locale(locale))
    }
}
