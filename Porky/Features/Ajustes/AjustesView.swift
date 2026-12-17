import SwiftUI
import SwiftData
import SharedKit

struct AjustesView: View {
    @Environment(AppState.self) private var appState
    @AppStorage("appLockEnabled") private var lockEnabled = false
    @State private var showNoBiometryAlert = false

    @Environment(\.modelContext) private var context
    @State private var generating = false
    @State private var lastSeedInfo: String?

    var body: some View {
        @Bindable var appState = appState
        return NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Ajustes")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)

                    settingsCard {
                        sectionTitle("Seguridad y privacidad")
                        Toggle("Bloqueo con Face ID", isOn: faceIDBinding)
                            .tint(Theme.green)
                        Hairline()
                        Toggle("Ocultar importes", isOn: $appState.amountsHidden)
                            .tint(Theme.green)
                    }

                    settingsCard {
                        sectionTitle("Gestión")
                        NavigationLink { CategoriasListView() } label: { managementRow("Categorías", icon: "tag") }
                            .buttonStyle(.plain)
                        Hairline()
                        NavigationLink { CuentasListView() } label: { managementRow("Cuentas", icon: "creditcard") }
                            .buttonStyle(.plain)
                        Hairline()
                        NavigationLink { RecurrentesListView() } label: { managementRow("Recurrentes", icon: "repeat") }
                            .buttonStyle(.plain)
                    }

                    settingsCard {
                        sectionTitle("Copia de seguridad")
                        BackupSection()
                    }

                    settingsCard {
                        sectionTitle("Recordatorios")
                        RemindersSection()
                    }

                    #if DEBUG
                    settingsCard {
                        sectionTitle("Debug")
                        Button {
                            generating = true
                            Task {
                                let n = await TestDataGenerator.importTestData(count: 5000, container: context.container)
                                lastSeedInfo = "Generados \(n) movimientos"
                                generating = false
                            }
                        } label: {
                            HStack {
                                Label("Generar 5.000 de prueba", systemImage: "wand.and.stars")
                                    .foregroundStyle(Theme.textPrimary)
                                if generating { Spacer(); ProgressView().tint(Theme.green) }
                            }
                        }
                        .disabled(generating)
                        Hairline()
                        Button {
                            let n = TestDataGenerator.deleteAllTransactions(container: context.container)
                            lastSeedInfo = "Borrados \(n) movimientos"
                        } label: {
                            Label("Borrar todos los movimientos", systemImage: "trash")
                                .foregroundStyle(Theme.coral)
                        }
                        .disabled(generating)
                        if let lastSeedInfo {
                            Text(lastSeedInfo).font(.system(size: 12)).foregroundStyle(Theme.textTertiary)
                        }
                    }
                    #endif

                    footer
                }
                .padding(.horizontal, 20)
                .padding(.top, 78)
                .padding(.bottom, 12)
            }
            .scrollIndicators(.hidden)
            .toolbar(.hidden, for: .navigationBar)
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 84) }
            .alert("Face ID no disponible", isPresented: $showNoBiometryAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Configura Face ID o un código en los Ajustes del iPhone para usar el bloqueo.")
            }
        }
    }

    // MARK: - Piezas

    private var faceIDBinding: Binding<Bool> {
        Binding(
            get: { lockEnabled },
            set: { wantOn in
                if wantOn && !LABiometricAuth().canEvaluate() {
                    showNoBiometryAlert = true
                } else {
                    lockEnabled = wantOn
                }
            }
        )
    }

    private func settingsCard<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(cornerRadius: 18)
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(Theme.textSecondary)
    }

    private func managementRow(_ name: String, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15))
                .foregroundStyle(Theme.textSecondary)
                .frame(width: 24)
            Text(name)
                .font(.system(size: 15))
                .foregroundStyle(Theme.textPrimary)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.textTertiary)
        }
        .contentShape(Rectangle())
    }

    private var footer: some View {
        VStack(spacing: 6) {
            PorkyMark(width: 22)
            Text("Porky · v1.0")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textSecondary)
            Text("100% local, sin anuncios, sin cuentas.")
                .font(.system(size: 11))
                .foregroundStyle(Theme.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 12)
    }
}
