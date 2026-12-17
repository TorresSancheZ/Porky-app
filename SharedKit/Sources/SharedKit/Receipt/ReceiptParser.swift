import Foundation

public struct ReceiptScan: Equatable, Sendable {
    public var amount: Decimal?
    public var date: Date?
    public var merchant: String?
    public init(amount: Decimal? = nil, date: Date? = nil, merchant: String? = nil) {
        self.amount = amount
        self.date = date
        self.merchant = merchant
    }
}

public enum ReceiptParser {
    public static func parse(lines: [String], calendar: Calendar = .current) -> ReceiptScan {
        ReceiptScan(amount: extractAmount(lines),
                    date: extractDate(lines, calendar: calendar),
                    merchant: extractMerchant(lines))
    }

    private static let posix = Locale(identifier: "en_US_POSIX")
    private static let noise = ["FACTURA", "TICKET", "SIMPLIFICADA", "CIF", "NIF", "IVA", "TEL"]
    private static let payment = ["EFECTIVO", "ENTREGADO", "CAMBIO", "DEVUELTO", "DEVOLUCION"]

    private static func words(in line: String) -> [String] {
        line.folding(options: .diacriticInsensitive, locale: posix)
            .uppercased()
            .split { !$0.isLetter }
            .map(String.init)
    }

    private static func extractAmount(_ lines: [String]) -> Decimal? {
        var keyword: [Decimal] = []
        for (i, line) in lines.enumerated() {
            let up = line.uppercased()
            guard up.contains("TOTAL") || up.contains("IMPORTE") else { continue }
            if up.contains("SUBTOTAL") { continue }
            if let a = amountsIn(line).max() { keyword.append(a) }
            else if i + 1 < lines.count, let a = amountsIn(lines[i + 1]).max() { keyword.append(a) }
            else if let a = soleInteger(in: line) { keyword.append(a) }
            else if i + 1 < lines.count, let a = soleInteger(in: lines[i + 1]) { keyword.append(a) }
        }
        if let a = keyword.max() { return a }
        return lines
            .filter { !words(in: $0).contains(where: { payment.contains($0) }) }
            .flatMap(amountsIn).max()
    }

    private static func amountsIn(_ line: String) -> [Decimal] {
        line.matches(of: /\d[\d.,]*[.,]\d{2}(?!\d)(?!\s*%)/).compactMap { normalizeAmount(String($0.output)) }
    }

    private static func normalizeAmount(_ raw: String) -> Decimal? {
        guard let lastSep = raw.lastIndex(where: { $0 == "," || $0 == "." }) else { return nil }
        let intPart = raw[..<lastSep].filter(\.isNumber)
        let decPart = raw[raw.index(after: lastSep)...].filter(\.isNumber)
        return Decimal(string: "\(intPart).\(decPart)", locale: posix)
    }

    private static func soleInteger(in line: String) -> Decimal? {
        let numbers = line.matches(of: /\d+/).map { String($0.output) }
        guard numbers.count == 1, let only = numbers.first, let value = Int(only) else { return nil }
        return Decimal(value)
    }

    private static func extractDate(_ lines: [String], calendar: Calendar) -> Date? {
        for line in lines {
            if let iso = line.firstMatch(of: /(\d{4})[-\/.](\d{1,2})[-\/.](\d{1,2})/) {
                if let date = validDate(day: Int(iso.output.3) ?? 0, month: Int(iso.output.2) ?? 0, year: Int(iso.output.1) ?? 0, calendar: calendar) {
                    return date
                }
                continue  // línea con forma ISO: no reinterpretar un trozo como dd/mm
            }
            if let m = line.firstMatch(of: /(\d{1,2})[\/.\-](\d{1,2})[\/.\-](\d{2,4})/) {
                var y = Int(m.output.3) ?? 0
                if y < 100 { y += 2000 }
                if let date = validDate(day: Int(m.output.1) ?? 0, month: Int(m.output.2) ?? 0, year: y, calendar: calendar) {
                    return date
                }
            }
        }
        return nil
    }

    private static func validDate(day: Int, month: Int, year: Int, calendar: Calendar) -> Date? {
        guard (1...31).contains(day), (1...12).contains(month) else { return nil }
        guard let date = calendar.date(from: DateComponents(year: year, month: month, day: day)) else { return nil }
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        guard c.year == year, c.month == month, c.day == day else { return nil }
        return date
    }

    private static func extractMerchant(_ lines: [String]) -> String? {
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            guard trimmed.filter(\.isLetter).count >= 3 else { continue }
            if words(in: trimmed).contains(where: { noise.contains($0) }) { continue }
            return trimmed
        }
        return nil
    }
}
