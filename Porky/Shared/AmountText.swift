import SwiftUI
import SharedKit

/// Muestra un importe en € usando `MoneyFormat`, enmascarado a "•••• €" cuando
/// `AppState.amountsHidden` está activo. El color/fuente los aplica quien lo usa.
struct AmountText: View {
    let amount: Decimal
    var signed: Bool = false

    @Environment(AppState.self) private var appState

    var body: some View {
        Text(MoneyFormat.string(amount, signed: signed, hidden: appState.amountsHidden))
    }
}
