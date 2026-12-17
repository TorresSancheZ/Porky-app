import Testing
import Foundation
@testable import SharedKit

@Test func filtroVacioAceptaTodo() {
    let f = TransactionFilter()
    #expect(f.isEmpty)
    #expect(f.matches(type: .expense, categoryID: UUID(), accountID: UUID(), tagIDs: [], note: nil, date: .now))
}

@Test func filtroPorTipoYCategoria() {
    let cat = UUID()
    var f = TransactionFilter()
    f.type = .expense
    f.categoryID = cat
    #expect(f.matches(type: .expense, categoryID: cat, accountID: nil, tagIDs: [], note: nil, date: .now))
    #expect(!f.matches(type: .income, categoryID: cat, accountID: nil, tagIDs: [], note: nil, date: .now))
    #expect(!f.matches(type: .expense, categoryID: UUID(), accountID: nil, tagIDs: [], note: nil, date: .now))
}

@Test func filtroPorTagYTextoEnNota() {
    let tag = UUID()
    var f = TransactionFilter()
    f.tagID = tag
    f.searchText = "merca"
    #expect(f.matches(type: .expense, categoryID: nil, accountID: nil, tagIDs: [tag], note: "Mercadona", date: .now))
    #expect(!f.matches(type: .expense, categoryID: nil, accountID: nil, tagIDs: [], note: "Mercadona", date: .now))
    #expect(!f.matches(type: .expense, categoryID: nil, accountID: nil, tagIDs: [tag], note: "Repsol", date: .now))
}
