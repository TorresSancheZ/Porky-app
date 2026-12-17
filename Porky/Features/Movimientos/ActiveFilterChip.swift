import SwiftUI

/// Píldora glass que muestra el filtro activo (p. ej. una categoría) con "×" para limpiarlo.
struct ActiveFilterChip: View {
    let label: String
    let onClear: () -> Void

    var body: some View {
        HStack(spacing: 6) {
            Text(label)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
            Button(action: onClear) {
                Image(systemName: "xmark")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(Theme.textSecondary)
            }
            .buttonStyle(PressableScale(scale: 0.85))
            .accessibilityLabel("Quitar filtro")
        }
        .padding(.vertical, 5)
        .padding(.horizontal, 10)
        .glassCard(cornerRadius: 100)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
