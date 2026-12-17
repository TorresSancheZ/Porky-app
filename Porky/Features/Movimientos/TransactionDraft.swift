// Porky/Features/Movimientos/TransactionDraft.swift
import Foundation
import SharedKit

struct TransactionDraft {
    var type: SharedKit.TransactionType
    var amount: Decimal
    var category: SharedKit.Category?
    var account: SharedKit.Account?
    var date: Date
    var note: String?
}
