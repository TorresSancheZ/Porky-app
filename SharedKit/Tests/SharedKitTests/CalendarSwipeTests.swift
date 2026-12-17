import XCTest
@testable import SharedKit

final class CalendarSwipeTests: XCTestCase {
    func test_swipeIzquierda_avanzaUnMes() {
        XCTAssertEqual(CalendarSwipe.monthDelta(dx: -60, dy: 10), 1)
    }
    func test_swipeDerecha_retrocedeUnMes() {
        XCTAssertEqual(CalendarSwipe.monthDelta(dx: 60, dy: 10), -1)
    }
    func test_gestoVerticalDominante_noCambiaMes() {
        XCTAssertEqual(CalendarSwipe.monthDelta(dx: -60, dy: 80), 0)
    }
    func test_desplazamientoHorizontalCorto_noCambiaMes() {
        XCTAssertEqual(CalendarSwipe.monthDelta(dx: -30, dy: 5), 0)
    }
    func test_justoEnElUmbral_noCambiaMes() {
        XCTAssertEqual(CalendarSwipe.monthDelta(dx: -50, dy: 0), 0)
    }
}
