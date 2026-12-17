import Testing
import Foundation
@testable import SharedKit

@Test func decimalStringRoundTripPreservaExactitud() throws {
    let valores = ["1234.56", "0.10", "85.50", "0"].map { Decimal(string: $0, locale: Locale(identifier: "en_US_POSIX"))! }
    for v in valores {
        let s = BackupDecimal.string(v)
        #expect(try BackupDecimal.decimal(s) == v)
    }
}

@Test func decimalStringUsaPuntoIndependienteDeLocale() {
    #expect(BackupDecimal.string(Decimal(string: "1234.5")!) == "1234.5")
}

@Test func decimalDecodeInvalidoLanza() {
    #expect(throws: BackupError.corruptData) { _ = try BackupDecimal.decimal("no-numero") }
}

@Test func backupFileCodableRoundTrip() throws {
    let file = BackupFile(
        formatVersion: 1, exportedAt: Date(timeIntervalSince1970: 0), appVersion: "1.0",
        accounts: [BackupAccount(id: UUID(), name: "Banco", type: "bank", currencyCode: "EUR",
                                 initialBalance: "100.00", icon: "creditcard", colorHex: "#7AA2FF")],
        categories: [], tags: [], savingsGoals: [], savingsContributions: [], transactions: [])
    let enc = JSONEncoder(); enc.dateEncodingStrategy = .iso8601
    let dec = JSONDecoder(); dec.dateDecodingStrategy = .iso8601
    let back = try dec.decode(BackupFile.self, from: enc.encode(file))
    #expect(back.formatVersion == 1)
    #expect(back.accounts.first?.name == "Banco")
}
