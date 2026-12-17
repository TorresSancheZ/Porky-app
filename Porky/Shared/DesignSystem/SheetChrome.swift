import SwiftUI

/// Cromo compartido del cuerpo de los sheets del rediseño: botón "Guardar" primario,
/// título de sección y hairline. Complementa a `PorkySheet` (fondo + cabecera).

/// Botón primario de los formularios: verde cuando `enabled`, glass tenue si no.
struct SaveButton: View {
    var title: String = "Guardar"
    let enabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(enabled ? Theme.bg : Color.white.opacity(0.5))
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(enabled ? Theme.green : Color.white.opacity(0.08),
                            in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(PressableScale())
        .disabled(!enabled)
    }
}

/// Título de sección de formulario (13/semibold, secundario, alineado a la izquierda).
struct SheetSectionTitle: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(Theme.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Hairline divisoria (0.5 pt, glassStroke) para separar filas dentro de un glassCard.
struct Hairline: View {
    var body: some View { Rectangle().fill(Theme.glassStroke).frame(height: 0.5) }
}
