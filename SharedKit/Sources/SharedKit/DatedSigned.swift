import Foundation

/// Algo que tiene fecha y un importe con signo (+ ingreso, − gasto).
/// Permite agrupar tanto TransactionSnapshot (tests) como Transaction (UI).
public protocol DatedSigned {
    var date: Date { get }
    var signedAmount: Decimal { get }
}

extension TransactionSnapshot: DatedSigned {
    public var signedAmount: Decimal { type == .income ? amount : -amount }
}

extension Transaction: DatedSigned {
    public var signedAmount: Decimal { type == .income ? amount : -amount }
}
