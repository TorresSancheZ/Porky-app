// TestDataGeneratorTests.swift
import Testing
import Foundation
@testable import SharedKit

private func anchorNow() -> Date {
    var c = DateComponents(); c.year = 2026; c.month = 6; c.day = 21; c.hour = 12
    var cal = Calendar(identifier: .gregorian); cal.timeZone = TimeZone(identifier: "UTC")!
    return cal.date(from: c)!
}

private let expenseCats = ["Comida", "Transporte", "Ocio"]
private let incomeCats = ["Nómina", "Otros ingresos"]
private let accounts = ["Efectivo"]

@Test func generaLaCantidadPedida() {
    let specs = TestDataGenerator.generate(count: 500, expenseCategoryNames: expenseCats,
        incomeCategoryNames: incomeCats, accountNames: accounts, now: anchorNow())
    #expect(specs.count == 500)
}

@Test func todosLosImportesSonPositivos() {
    let specs = TestDataGenerator.generate(count: 300, expenseCategoryNames: expenseCats,
        incomeCategoryNames: incomeCats, accountNames: accounts, now: anchorNow())
    #expect(specs.allSatisfy { $0.amount > 0 })
}

@Test func fechasDentroDelRango() {
    let now = anchorNow()
    let specs = TestDataGenerator.generate(count: 300, expenseCategoryNames: expenseCats,
        incomeCategoryNames: incomeCats, accountNames: accounts, now: now, yearsBack: 5)
    let cal = Calendar(identifier: .gregorian)
    let lower = cal.date(byAdding: .year, value: -5, to: now)!
    #expect(specs.allSatisfy { $0.date >= lower && $0.date <= now })
}

@Test func gastosUsanCategoriasDeGastoEIngresosDeIngreso() {
    let specs = TestDataGenerator.generate(count: 400, expenseCategoryNames: expenseCats,
        incomeCategoryNames: incomeCats, accountNames: accounts, now: anchorNow())
    for s in specs {
        if s.type == .expense { #expect(expenseCats.contains(s.categoryName)) }
        else { #expect(incomeCats.contains(s.categoryName)) }
    }
}

@Test func hayMezclaDeIngresosYGastos() {
    let specs = TestDataGenerator.generate(count: 400, expenseCategoryNames: expenseCats,
        incomeCategoryNames: incomeCats, accountNames: accounts, now: anchorNow())
    #expect(specs.contains { $0.type == .income })
    #expect(specs.contains { $0.type == .expense })
}

@Test func esDeterministaConLaMismaSemilla() {
    let a = TestDataGenerator.generate(count: 200, expenseCategoryNames: expenseCats,
        incomeCategoryNames: incomeCats, accountNames: accounts, now: anchorNow(), seed: 99)
    let b = TestDataGenerator.generate(count: 200, expenseCategoryNames: expenseCats,
        incomeCategoryNames: incomeCats, accountNames: accounts, now: anchorNow(), seed: 99)
    #expect(a == b)
}
