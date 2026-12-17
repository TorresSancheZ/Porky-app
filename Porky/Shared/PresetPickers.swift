import SwiftUI

/// Rejilla de iconos SF Symbols seleccionable.
struct IconGridPicker: View {
    let icons: [String]
    @Binding var selection: String
    let tint: Color

    private let columns = [GridItem(.adaptive(minimum: 44), spacing: 12)]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(icons, id: \.self) { symbol in
                Button { selection = symbol } label: {
                    Image(systemName: symbol)
                        .font(.title3)
                        .foregroundStyle(selection == symbol ? tint : Theme.textPrimary)
                        .frame(width: 44, height: 44)
                        .background(selection == symbol ? tint.opacity(0.25) : Theme.glassFill,
                                    in: RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10)
                            .strokeBorder(selection == symbol ? tint : Color.clear, lineWidth: 2))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection == symbol ? [.isSelected] : [])
            }
        }
    }
}

/// Rejilla de colores (hex "#RRGGBB") seleccionable.
struct ColorGridPicker: View {
    let colors: [String]
    @Binding var selection: String

    private let columns = [GridItem(.adaptive(minimum: 44), spacing: 12)]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(colors, id: \.self) { hex in
                Button { selection = hex } label: {
                    Circle()
                        .fill(Color(hex: hex))
                        .frame(width: 32, height: 32)
                        .overlay(Circle().strokeBorder(Theme.textPrimary, lineWidth: selection == hex ? 2 : 0))
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection == hex ? [.isSelected] : [])
            }
        }
    }
}
