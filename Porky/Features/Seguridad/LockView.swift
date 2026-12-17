import SwiftUI

/// Overlay mostrado mientras la app está bloqueada. Fondo de marca opaco (sin datos
/// reales detrás) + tarjeta de material esmerilado con el glyph de Face ID animado.
struct LockView: View {
    @Environment(AppLockController.self) private var lock
    @State private var pulse = false

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            LinearGradient(
                colors: [Color(.systemBackground), Color.accentColor.opacity(0.18)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 22) {
                Image(systemName: "faceid")
                    .font(.system(size: 56))
                    .foregroundStyle(.tint)
                    .scaleEffect(pulse ? 1.08 : 0.92)
                    .opacity(pulse ? 1.0 : 0.6)
                    .animation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true), value: pulse)

                Text("Porky está bloqueado").font(.headline)

                Button {
                    Task { await lock.attemptUnlock() }
                } label: {
                    Label("Desbloquear", systemImage: "faceid")
                        .frame(maxWidth: 220)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(32)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .padding(40)
        }
        .onAppear { pulse = true }
    }
}

/// Cobertura opaca para el cambiador de apps mientras la app no está activa. A juego
/// con LockView (mismo fondo de marca + logo).
struct PrivacyCoverView: View {
    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            LinearGradient(
                colors: [Color(.systemBackground), Color.accentColor.opacity(0.18)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            Image("PorkyLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 96, height: 96)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .opacity(0.9)
        }
    }
}
