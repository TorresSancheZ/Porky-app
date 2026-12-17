import Foundation

public enum MovimientosWindow {
    /// Nº de meses que la lista carga al abrirse sin filtros. El mes actual cuenta como 1;
    /// si hoy está en los primeros 5 días del mes, se añade el mes anterior para que la
    /// lista no se vea casi vacía al empezar el mes.
    public static func initialMonthsBack(today: Date, calendar: Calendar = .current) -> Int {
        calendar.component(.day, from: today) <= 5 ? 2 : 1
    }

    /// Límite inferior (inclusive) del rango cargado: inicio del mes de hace
    /// `monthsBack - 1` meses respecto al mes de `today`. `monthsBack` se trata como ≥ 1.
    public static func lowerBound(today: Date, monthsBack: Int, calendar: Calendar = .current) -> Date {
        let months = max(1, monthsBack)
        let startOfCurrent = calendar.dateInterval(of: .month, for: today)?.start ?? today
        return calendar.date(byAdding: .month, value: -(months - 1), to: startOfCurrent) ?? startOfCurrent
    }

}
