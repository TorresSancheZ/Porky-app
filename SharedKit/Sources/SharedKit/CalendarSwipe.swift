import Foundation

/// Decide el cambio de mes a partir del desplazamiento de un gesto de arrastre.
/// `+1` (mes siguiente) al deslizar a la izquierda, `-1` (mes anterior) a la derecha,
/// `0` si el gesto no es un swipe horizontal claro (vertical dominante o muy corto).
public enum CalendarSwipe {
    public static func monthDelta(dx: Double, dy: Double, threshold: Double = 50) -> Int {
        guard abs(dx) > abs(dy), abs(dx) > threshold else { return 0 }
        return dx < 0 ? 1 : -1
    }
}
