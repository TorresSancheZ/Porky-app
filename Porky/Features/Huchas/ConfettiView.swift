import SwiftUI

/// Lluvia breve de confeti. Autocontenido: aparece, cae y se desvanece.
struct ConfettiView: View {
    private let pieces = (0..<60).map { _ in ConfettiPiece() }
    @State private var falling = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(pieces) { piece in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(piece.color)
                        .frame(width: 8, height: 12)
                        .rotationEffect(.degrees(falling ? piece.rotation : 0))
                        .position(
                            x: piece.x * geo.size.width,
                            y: falling ? geo.size.height + 40 : -40
                        )
                        .opacity(falling ? 0 : 1)
                        .animation(.easeIn(duration: piece.duration).delay(piece.delay), value: falling)
                }
            }
            .allowsHitTesting(false)
            .onAppear { falling = true }
        }
    }
}

private struct ConfettiPiece: Identifiable {
    let id = UUID()
    let x = Double.random(in: 0...1)
    let rotation = Double.random(in: 180...720)
    let duration = Double.random(in: 1.2...2.2)
    let delay = Double.random(in: 0...0.4)
    let color: Color = [.red, .blue, .green, .yellow, .orange, .purple, .pink].randomElement()!
}
