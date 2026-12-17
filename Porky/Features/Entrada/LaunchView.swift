import SwiftUI

/// Splash de marca mostrado en cada arranque: el cerdito entra con un "pop" y una
/// moneda cae dentro. Llama a `onFinished` cuando la secuencia termina (~0,7 s).
struct LaunchView: View {
    let onFinished: () -> Void

    @State private var logoScale: CGFloat = 0.8
    @State private var logoOpacity: Double = 0
    @State private var coinOpacity: Double = 0
    @State private var coinOffsetY: CGFloat = -96
    @State private var coinScale: CGFloat = 1

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            LinearGradient(
                colors: [Color(.systemBackground), Color.accentColor.opacity(0.14)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            ZStack {
                Image("PorkyLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 140, height: 140)
                    .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                    .scaleEffect(logoScale)
                    .opacity(logoOpacity)

                // La moneda cae desde arriba hasta la ranura de la hucha (~y -32, ligeramente
                // a la izquierda) y "entra" desvaneciéndose y encogiéndose.
                Image(systemName: "eurosign.circle.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(.yellow)
                    .opacity(coinOpacity)
                    .scaleEffect(coinScale)
                    .offset(x: -4, y: coinOffsetY)
            }
        }
        .task {
            // Secuencia ágil (~0,7 s): el cerdito entra, la moneda cae a la ranura y se mete
            // dentro, y enseguida cedemos el paso al Face ID. Cada espera cubre su animación.
            withAnimation(.spring(response: 0.35, dampingFraction: 0.62)) {
                logoScale = 1.0
                logoOpacity = 1
            }
            try? await Task.sleep(for: .milliseconds(180))
            coinOpacity = 1
            withAnimation(.easeIn(duration: 0.28)) {
                coinOffsetY = -32
            }
            try? await Task.sleep(for: .milliseconds(290))
            withAnimation(.easeOut(duration: 0.20)) {
                coinScale = 0.3
                coinOpacity = 0
            }
            try? await Task.sleep(for: .milliseconds(230))
            onFinished()
        }
    }
}
