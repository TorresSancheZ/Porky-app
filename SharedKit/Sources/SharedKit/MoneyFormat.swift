import Foundation

/// Formato de dinero centralizado de la app: "1,234.56 €" / "+5.00 €" / "−5.00 €",
/// o "•••• €" cuando los importes están ocultos. El signo `−` es U+2212 (menos tipográfico).
public enum MoneyFormat {
    public static func string(_ value: Decimal, signed: Bool = false, hidden: Bool = false,
                              minFractionDigits: Int = 2, maxFractionDigits: Int = 2,
                              locale: Locale = .current) -> String {
        if hidden { return "•••• €" }
        let fraction = minFractionDigits...maxFractionDigits
        if signed {
            let magnitude = abs(value).formatted(.number.precision(.fractionLength(fraction)).locale(locale))
            let symbol = value >= 0 ? "+" : "−"
            return "\(symbol)\(magnitude) €"
        }
        let number = value.formatted(.number.precision(.fractionLength(fraction)).locale(locale))
        return "\(number) €"
    }
}
