import SwiftUI

/// Fondo global del rediseño: base #08090A con glow radial verde en la esquina
/// superior izquierda. Se coloca una sola vez detrás de todo el contenido.
struct AppBackground: View {
    var body: some View {
        Theme.bg
            .overlay(alignment: .topLeading) {
                RadialGradient(colors: [Theme.glow, .clear],
                               center: UnitPoint(x: 0.2, y: 0.0),
                               startRadius: 0, endRadius: 440)
                    .ignoresSafeArea()
            }
            .ignoresSafeArea()
    }
}
