import SwiftUI

/// Isotipo de Porky: óvalo verde con dos "fosas nasales" oscuras.
struct PorkyMark: View {
    var width: CGFloat = 22
    private var height: CGFloat { width * 16 / 22 }

    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            func rect(cx: CGFloat, cy: CGFloat, rx: CGFloat, ry: CGFloat) -> CGRect {
                CGRect(x: (cx - rx) / 22 * w, y: (cy - ry) / 16 * h,
                       width: rx * 2 / 22 * w, height: ry * 2 / 16 * h)
            }
            ctx.fill(Path(ellipseIn: rect(cx: 11, cy: 8, rx: 10, ry: 7)), with: .color(Theme.green))
            ctx.fill(Path(ellipseIn: rect(cx: 7, cy: 8.5, rx: 1.5, ry: 2)), with: .color(Theme.bg))
            ctx.fill(Path(ellipseIn: rect(cx: 13.5, cy: 8.5, rx: 1.5, ry: 2)), with: .color(Theme.bg))
        }
        .frame(width: width, height: height)
    }
}
