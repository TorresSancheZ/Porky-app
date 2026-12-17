import XCTest
@testable import SharedKit

final class MonthGridLayoutTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }
    private func date(_ y: Int, _ m: Int, _ d: Int) -> Date {
        cal.date(from: DateComponents(year: y, month: m, day: d))!
    }
    private func day(_ d: Date?) -> Int? {
        d.map { cal.component(.day, from: $0) }
    }

    func test_mesQueEmpiezaEnLunes_sinHuecoInicial() {
        let weeks = MonthGridLayout.weeks(forMonth: date(2024, 1, 10), calendar: cal)
        XCTAssertEqual(weeks.count, 5)                 // 31 días desde lunes → 5 filas
        XCTAssertTrue(weeks.allSatisfy { $0.count == 7 })
        XCTAssertEqual(day(weeks[0][0]), 1)            // lunes = día 1, sin nil inicial
        XCTAssertNil(weeks[4][3])                      // 29,30,31 y luego nil
        let dias = weeks.flatMap { $0 }.compactMap { day($0) }
        XCTAssertEqual(dias, Array(1...31))
    }

    func test_mesQueEmpiezaEnJueves_tresHuecosIniciales() {
        let weeks = MonthGridLayout.weeks(forMonth: date(2024, 2, 5), calendar: cal)
        XCTAssertNil(weeks[0][0])                      // lun
        XCTAssertNil(weeks[0][1])                      // mar
        XCTAssertNil(weeks[0][2])                      // mié
        XCTAssertEqual(day(weeks[0][3]), 1)            // jueves = día 1
        let dias = weeks.flatMap { $0 }.compactMap { day($0) }
        XCTAssertEqual(dias, Array(1...29))            // bisiesto
    }
}
