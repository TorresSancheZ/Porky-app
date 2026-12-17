import XCTest
@testable import SharedKit

final class BudgetStatusTests: XCTestCase {

    // MARK: - Umbrales de estado
    func test_estado_ok_pordebajodel80() {
        XCTAssertEqual(BudgetCalculator.state(fraction: 0.0), .ok)
        XCTAssertEqual(BudgetCalculator.state(fraction: 0.79), .ok)
    }
    func test_estado_warning_entre80y100() {
        XCTAssertEqual(BudgetCalculator.state(fraction: 0.80), .warning)
        XCTAssertEqual(BudgetCalculator.state(fraction: 0.99), .warning)
    }
    func test_estado_over_desde100() {
        XCTAssertEqual(BudgetCalculator.state(fraction: 1.0), .over)
        XCTAssertEqual(BudgetCalculator.state(fraction: 1.5), .over)
    }

    // MARK: - BudgetProgress derivados
    func test_remaining_positivoYNegativo() {
        let bajo = BudgetProgress(categoryID: UUID(), limit: 100, spent: 30)
        XCTAssertEqual(bajo.remaining, 70)
        let pasado = BudgetProgress(categoryID: UUID(), limit: 100, spent: 130)
        XCTAssertEqual(pasado.remaining, -30)
    }
    func test_fraction_conCentimos() {
        let p = BudgetProgress(categoryID: UUID(), limit: 200, spent: 150.50)
        XCTAssertEqual(p.fraction, 0.7525, accuracy: 0.0001)
        XCTAssertEqual(p.state, .ok)
    }
    func test_fraction_limiteCero_esCeroYok() {
        let p = BudgetProgress(categoryID: UUID(), limit: 0, spent: 50)
        XCTAssertEqual(p.fraction, 0)
        XCTAssertEqual(p.state, .ok)
    }
    func test_state_justoEn100_esOver() {
        let p = BudgetProgress(categoryID: UUID(), limit: 50, spent: 50)
        XCTAssertEqual(p.state, .over)
    }

    // MARK: - progresses (cruce gasto x topes)
    func test_progresses_ignoraCategoriasSinTope() {
        let conTope = UUID()
        let sinTope = UUID()
        let result = BudgetCalculator.progresses(
            spentByCategory: [conTope: 40, sinTope: 999],
            limits: [conTope: 100]
        )
        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result.first?.categoryID, conTope)
        XCTAssertEqual(result.first?.spent, 40)
    }
    func test_progresses_ignoraTopesNoPositivos() {
        let id = UUID()
        let result = BudgetCalculator.progresses(spentByCategory: [id: 10], limits: [id: 0])
        XCTAssertTrue(result.isEmpty)
    }
    func test_progresses_gastoCeroCuandoNoHayMovimientos() {
        let id = UUID()
        let result = BudgetCalculator.progresses(spentByCategory: [:], limits: [id: 100])
        XCTAssertEqual(result.first?.spent, 0)
        XCTAssertEqual(result.first?.state, .ok)
    }

    // MARK: - projectedState (aviso al añadir)
    func test_projectedState_cruzaAWarning() {
        // 70 gastado de 100, sumo 15 -> 85% -> warning
        XCTAssertEqual(BudgetCalculator.projectedState(currentSpent: 70, limit: 100, adding: 15), .warning)
    }
    func test_projectedState_cruzaAOver() {
        XCTAssertEqual(BudgetCalculator.projectedState(currentSpent: 90, limit: 100, adding: 20), .over)
    }
    func test_projectedState_topeCero_esOk() {
        XCTAssertEqual(BudgetCalculator.projectedState(currentSpent: 90, limit: 0, adding: 20), .ok)
    }
}
