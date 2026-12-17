import SwiftUI

/// Mini gráfico de línea (últimos meses) para la tarjeta hero. Normaliza al min/max
/// de la serie; con valores iguales dibuja una línea centrada.
struct MonthlySparkline: View {
    let values: [Decimal]

    var body: some View {
        GeometryReader { geo in
            let pts = points(in: geo.size)
            Path { path in
                guard let first = pts.first else { return }
                path.move(to: first)
                for p in pts.dropFirst() { path.addLine(to: p) }
            }
            .stroke(Theme.green, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
        }
        .frame(width: 90, height: 24)
        .opacity(0.85)
    }

    private func points(in size: CGSize) -> [CGPoint] {
        let ys = values.map { ($0 as NSDecimalNumber).doubleValue }
        guard ys.count > 1 else { return [] }
        let minV = ys.min()!, maxV = ys.max()!, range = maxV - minV
        let stepX = size.width / CGFloat(ys.count - 1)
        return ys.enumerated().map { i, v in
            let ny = range == 0 ? 0.5 : (v - minV) / range
            return CGPoint(x: CGFloat(i) * stepX, y: size.height * (1 - CGFloat(ny)))
        }
    }
}
