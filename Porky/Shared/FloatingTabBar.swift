import SwiftUI

/// Tab bar flotante tipo píldora glass. Sustituye al TabView nativo.
struct FloatingTabBar: View {
    @Binding var selection: AppTab

    private struct Item: Identifiable {
        let tab: AppTab
        let icon: String
        let label: String
        var id: AppTab { tab }
    }
    private let items: [Item] = [
        .init(tab: .resumen, icon: "chart.pie.fill", label: "Resumen"),
        .init(tab: .movimientos, icon: "list.bullet", label: "Movimientos"),
        .init(tab: .huchas, icon: "banknote.fill", label: "Huchas"),
        .init(tab: .ajustes, icon: "gearshape.fill", label: "Ajustes"),
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items) { item in
                Button {
                    withAnimation(.easeInOut(duration: 0.3)) { selection = item.tab }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: item.icon).font(.system(size: 20))
                        Text(item.label).font(.system(size: 9.5, weight: .semibold))
                    }
                    .foregroundStyle(selection == item.tab ? Theme.green : Theme.textSecondary)
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PressableScale())
                .accessibilityLabel(item.label)
                .accessibilityAddTraits(selection == item.tab ? .isSelected : [])
            }
        }
        .padding(.horizontal, 8)
        .frame(height: 64)
        .background {
            Capsule().fill(Theme.tabBarFill).background(.ultraThinMaterial, in: Capsule())
        }
        .overlay(Capsule().strokeBorder(Theme.glassStroke, lineWidth: 1))
        .shadow(color: .black.opacity(0.35), radius: 12, x: 0, y: 8)
        .padding(.horizontal, 16)
        .padding(.bottom, 14)
    }
}
