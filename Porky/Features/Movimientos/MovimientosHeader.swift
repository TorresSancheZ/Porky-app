import SwiftUI

/// Cabecera in-content de Movimientos: título + entrada a filtros avanzados + botón "+".
struct MovimientosHeader: View {
    let filterActive: Bool
    let onFilters: () -> Void
    let onAdd: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text("Movimientos")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
            Spacer()
            Button(action: onFilters) {
                Image(systemName: filterActive ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                    .font(.system(size: 20))
                    .foregroundStyle(filterActive ? Theme.green : Theme.textSecondary)
            }
            .buttonStyle(PressableScale())
            .accessibilityLabel("Filtros")
            Button(action: onAdd) {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Theme.bg)
                    .frame(width: 34, height: 34)
                    .background(Theme.green, in: Circle())
                    .shadow(color: Theme.green.opacity(0.35), radius: 6, x: 0, y: 4)
            }
            .buttonStyle(PressableScale(scale: 0.9))
            .accessibilityLabel("Añadir movimiento")
        }
    }
}
