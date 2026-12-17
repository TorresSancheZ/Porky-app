import XCTest
@testable import SharedKit

final class MovimientosWindowTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }
    private func date(_ y: Int, _ m: Int, _ d: Int) -> Date {
        cal.date(from: DateComponents(year: y, month: m, day: d))!
    }

    // initialMonthsBack: primeros 5 días del mes → 2; resto → 1.
    func test_initialMonthsBack_primerosCincoDias_devuelve2() {
        XCTAssertEqual(MovimientosWindow.initialMonthsBack(today: date(2026, 6, 1), calendar: cal), 2)
        XCTAssertEqual(MovimientosWindow.initialMonthsBack(today: date(2026, 6, 5), calendar: cal), 2)
    }
    func test_initialMonthsBack_restoDelMes_devuelve1() {
        XCTAssertEqual(MovimientosWindow.initialMonthsBack(today: date(2026, 6, 6), calendar: cal), 1)
        XCTAssertEqual(MovimientosWindow.initialMonthsBack(today: date(2026, 6, 20), calendar: cal), 1)
    }

    // lowerBound: inicio del mes de hace (monthsBack-1) meses.
    func test_lowerBound_unMes_inicioDelMesActual() {
        XCTAssertEqual(MovimientosWindow.lowerBound(today: date(2026, 6, 15), monthsBack: 1, calendar: cal), date(2026, 6, 1))
    }
    func test_lowerBound_dosMeses_inicioDelMesAnterior() {
        XCTAssertEqual(MovimientosWindow.lowerBound(today: date(2026, 6, 15), monthsBack: 2, calendar: cal), date(2026, 5, 1))
    }
    func test_lowerBound_cruzaAnio() {
        XCTAssertEqual(MovimientosWindow.lowerBound(today: date(2026, 1, 10), monthsBack: 2, calendar: cal), date(2025, 12, 1))
    }
    func test_lowerBound_monthsBackMinimoEsUno() {
        // valores < 1 se tratan como 1 (no ampliar hacia el futuro)
        XCTAssertEqual(MovimientosWindow.lowerBound(today: date(2026, 6, 15), monthsBack: 0, calendar: cal), date(2026, 6, 1))
    }

}
