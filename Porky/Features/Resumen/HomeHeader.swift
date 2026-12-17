import SwiftUI

struct HomeHeader: View {
    @Environment(AppState.self) private var appState
    @AppStorage("userName") private var userName = ""

    private var greeting: String { userName.isEmpty ? "Hola 👋" : "Hola, \(userName)" }

    var body: some View {
        HStack {
            HStack(spacing: 9) {
                PorkyMark(width: 22)
                Text(greeting)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
            }
            Spacer()
            Button {
                appState.amountsHidden.toggle()
            } label: {
                Image(systemName: appState.amountsHidden ? "eye.slash" : "eye")
                    .font(.system(size: 15))
                    .foregroundStyle(Theme.textPrimary)
                    .frame(width: 36, height: 36)
                    .background(Theme.eyeButtonFill, in: Circle())
                    .overlay(Circle().strokeBorder(Theme.hairline, lineWidth: 0.5))
            }
            .buttonStyle(PressableScale(scale: 0.9))
            .accessibilityLabel(appState.amountsHidden ? "Mostrar importes" : "Ocultar importes")
        }
    }
}
