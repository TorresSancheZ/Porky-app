import SwiftUI

/// Superficie "liquid glass" estándar (relleno + borde). `hero` usa el relleno/borde
/// ligeramente más luminoso de la tarjeta de balance.
struct GlassCard: ViewModifier {
    var cornerRadius: CGFloat = 24
    var hero: Bool = false

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .background(hero ? Theme.glassHeroFill : Theme.glassFill, in: shape)
            .overlay(shape.strokeBorder(hero ? Theme.glassHeroStroke : Theme.glassStroke, lineWidth: 1))
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = 24, hero: Bool = false) -> some View {
        modifier(GlassCard(cornerRadius: cornerRadius, hero: hero))
    }
}
