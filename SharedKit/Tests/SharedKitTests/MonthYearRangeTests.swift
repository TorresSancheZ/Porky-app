import Testing
import Foundation
@testable import SharedKit

private func cal() -> Calendar {
    var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "Europe/Madrid")!; return c
}
private func day(_ y: Int, _ m: Int, _ d: Int) -> Date {
    cal().date(from: DateComponents(year: y, month: m, day: d))!
}

@Test func rangoConDatos() {
    let r = MonthYearRange.years(earliest: day(2024, 3, 1), selected: day(2026, 7, 1),
                                 now: day(2026, 7, 9), calendar: cal())
    #expect(r == 2024...2027)
}

@Test func rangoSinDatos() {
    let r = MonthYearRange.years(earliest: nil, selected: day(2026, 7, 1),
                                 now: day(2026, 7, 9), calendar: cal())
    #expect(r == 2026...2027)
}

@Test func rangoIncluyeSeleccionAnteriorAlPrimerDato() {
    let r = MonthYearRange.years(earliest: day(2024, 3, 1), selected: day(2020, 1, 1),
                                 now: day(2026, 7, 9), calendar: cal())
    #expect(r == 2020...2027)
}

@Test func rangoIncluyeSeleccionFutura() {
    let r = MonthYearRange.years(earliest: day(2024, 3, 1), selected: day(2030, 1, 1),
                                 now: day(2026, 7, 9), calendar: cal())
    #expect(r == 2024...2030)
}

@Test func rangoContieneSiempreElAnioSeleccionado() {
    let r = MonthYearRange.years(earliest: day(2024, 3, 1), selected: day(2025, 5, 1),
                                 now: day(2026, 7, 9), calendar: cal())
    #expect(r.contains(2025))
}
