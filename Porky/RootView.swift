import SwiftUI
import SharedKit

struct RootView: View {
    @Environment(AppState.self) private var appState
    @Environment(AppLockController.self) private var lock
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.modelContext) private var context
    @AppStorage("appLockEnabled") private var lockEnabled = false
    @State private var showSplash = true

    var body: some View {
        ZStack {
            // Gate excluyente: solo UNA rama existe a la vez. El contenido real (TabView con
            // los saldos) NO se construye hasta que no hay splash y el bloqueo está abierto;
            // así es imposible que se filtre mientras se pide Face ID o en los snapshots de iOS.
            if showSplash {
                LaunchView {
                    // Al terminar el splash: si hay bloqueo, activarlo de forma síncrona ANTES
                    // de quitar el splash, para que la rama que se revela sea LockView (nunca el
                    // contenido). El Face ID se pide justo después.
                    if lockEnabled { lock.isLocked = true }
                    Task { await lock.onLaunch(enabled: lockEnabled) }
                    withAnimation(.easeInOut(duration: 0.6)) { showSplash = false }
                }
                .transition(.opacity.combined(with: .scale(scale: 1.03)))
            } else if lock.isLocked {
                LockView()
                    // Bloqueo instantáneo y opaco (insertion: .identity); solo el desbloqueo anima.
                    .transition(.asymmetric(
                        insertion: .identity,
                        removal: .opacity.combined(with: .scale(scale: 1.03))
                    ))
            } else {
                content
                    // Cobertura opaca solo al ir a segundo plano (cuando iOS toma el snapshot
                    // del cambiador de apps). Usamos .background y NO .inactive a propósito: el
                    // prompt de Face ID pone la app en .inactive, y cubrir ahí hacía que el logo
                    // parpadeara justo después de desbloquear.
                    .overlay { if scenePhase == .background { PrivacyCoverView() } }
            }
        }
        .preferredColorScheme(.dark)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: lock.isLocked)
        .onShake { if !lock.isLocked && !showSplash { appState.amountsHidden.toggle() } }
        .onChange(of: scenePhase) { _, phase in
            Task { await lock.handleScenePhase(phase, enabled: lockEnabled) }
            if phase == .active {
                Task {
                    AutoBackupService.runIfDue(context: context)
                    try? RecurringService.prepareDue(context: context)
                    await RecurringNotificationScheduler.reconcile(context: context)
                }
            }
        }
        .sensoryFeedback(trigger: lock.isLocked) { old, new in
            (old && !new) ? .success : nil
        }
        .task {
            AutoBackupService.runIfDue(context: context)
            try? RecurringService.prepareDue(context: context)
            await RecurringNotificationScheduler.reconcile(context: context)
        }
    }

    private var content: some View {
        @Bindable var appState = appState
        return ZStack(alignment: .bottom) {
            AppBackground()
            // Las 4 pestañas se mantienen VIVAS a la vez (como el TabView nativo): así
            // conservan su @State al cambiar de pestaña (mes de Resumen, scroll/filtro de
            // Movimientos, subpágina de Ajustes). Se alterna visibilidad por opacidad; el
            // cambio de opacidad anima el fade de 0.3s.
            ZStack {
                tab(.resumen) { ResumenView() }
                tab(.movimientos) { MovimientosListView() }
                tab(.huchas) { HuchasListView() }
                tab(.ajustes) { AjustesView() }
            }
            FloatingTabBar(selection: $appState.selectedTab)
        }
        .animation(.easeInOut(duration: 0.3), value: appState.selectedTab)
    }

    @ViewBuilder
    private func tab<Content: View>(_ which: AppTab, @ViewBuilder _ view: () -> Content) -> some View {
        let active = appState.selectedTab == which
        view()
            .opacity(active ? 1 : 0)
            .allowsHitTesting(active)
            .zIndex(active ? 1 : 0)
    }
}
