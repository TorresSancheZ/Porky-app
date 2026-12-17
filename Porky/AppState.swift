import SwiftUI
import SharedKit

enum AppTab: Hashable {
    case resumen, movimientos, huchas, ajustes
}

@Observable
final class AppState {
    var selectedTab: AppTab = .resumen
    /// Filtro que Movimientos debe aplicar (consumo único). nil = sin petición.
    var requestedFilter: TransactionFilter?
    /// Importes ocultos en pantalla (gesto de shake). Estado de sesión.
    var amountsHidden = false

    /// Pide abrir Movimientos aplicando un filtro completo.
    func showMovimientos(filter: TransactionFilter) {
        selectedTab = .movimientos
        requestedFilter = filter
    }

    /// Conveniencia: abrir Movimientos filtrado por una categoría.
    func showMovimientos(filteringCategory id: UUID) {
        var f = TransactionFilter()
        f.categoryID = id
        showMovimientos(filter: f)
    }
}
