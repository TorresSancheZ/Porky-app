import SwiftUI

/// Tokens de diseño del rediseño 100% oscuro (handoff dark). Único sitio con valores
/// de color; las vistas usan `Theme.*` y nunca colores sueltos.
enum Theme {
    // Fondo
    static let bg = Color(hex: "#08090A")
    static let sheetBg = Color(hex: "#151618")   // fondo de los sheets modales
    static let glow = Color(hex: "#5AD17A").opacity(0.14)

    // Texto (label = base iOS 235,235,245 con opacidades del handoff)
    static let label = Color(red: 235/255, green: 235/255, blue: 245/255)
    static let textPrimary = Color(hex: "#F4F6F4")
    static let textSecondary = Color(red: 235/255, green: 235/255, blue: 245/255).opacity(0.55)
    static let textTertiary = Color(red: 235/255, green: 235/255, blue: 245/255).opacity(0.40)

    // Acentos
    static let green = Color(hex: "#5AD17A")
    static let coral = Color(hex: "#E06C75")

    // Superficies glass
    static let glassFill = Color.white.opacity(0.05)
    static let glassStroke = Color.white.opacity(0.08)
    static let glassHeroFill = Color.white.opacity(0.055)
    static let glassHeroStroke = Color.white.opacity(0.09)

    // Chips/barras
    static let tabBarFill = Color(red: 120/255, green: 120/255, blue: 128/255).opacity(0.22)
    static let eyeButtonFill = Color(red: 120/255, green: 120/255, blue: 128/255).opacity(0.28)
    static let trackFill = Color.white.opacity(0.08)
    static let circleFill = Color.white.opacity(0.06)   // fondo de botones circulares (flechas de mes)
    static let hairline = Color.white.opacity(0.12)      // bordes finos (botón de ojo)

    // Estado presupuesto: ámbar (aviso 80–99%), más suave que el naranja de sistema sobre glass oscuro
    static let amber = Color(hex: "#E6A94E")
}

/// Inicializa un Color desde un hex "#RRGGBB". Fallback gris si es nil/inválido.
extension Color {
    init(hex: String?) {
        guard let hex, hex.hasPrefix("#"), hex.count == 7,
              let value = Int(hex.dropFirst(), radix: 16) else {
            self = .gray
            return
        }
        self = Color(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }
}
