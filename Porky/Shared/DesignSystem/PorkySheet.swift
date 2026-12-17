import SwiftUI

/// Cromo compartido de los sheets del rediseño: fondo #151618, esquinas 28, grabber,
/// y cabecera in-content con título + botón × que cierra el sheet.
struct PorkySheet: ViewModifier {
    let title: String
    @Environment(\.dismiss) private var dismiss

    func body(content: Content) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.textSecondary)
                        .frame(width: 30, height: 30)
                        .background(Theme.glassFill, in: Circle())
                }
                .buttonStyle(PressableScale(scale: 0.9))
                .accessibilityLabel("Cerrar")
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 8)
            content
        }
        .presentationBackground(Theme.sheetBg)
        .presentationCornerRadius(28)
        .presentationDragIndicator(.visible)
    }
}

extension View {
    func porkySheet(title: String) -> some View { modifier(PorkySheet(title: title)) }
}
