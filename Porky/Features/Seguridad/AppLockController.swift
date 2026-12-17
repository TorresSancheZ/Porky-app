import SwiftUI
import Observation

/// Estado de bloqueo de la app. Bloquea al pasar a segundo plano y pide
/// autenticación al arrancar/volver, solo si el bloqueo está activo en Ajustes.
@MainActor
@Observable
final class AppLockController {
    var isLocked = false

    private let auth: BiometricAuthenticating
    private var authenticating = false

    init(auth: BiometricAuthenticating = LABiometricAuth()) {
        self.auth = auth
    }

    func onLaunch(enabled: Bool) async {
        guard enabled else { isLocked = false; return }
        isLocked = true
        await attemptUnlock()
    }

    func handleScenePhase(_ phase: ScenePhase, enabled: Bool) async {
        guard enabled else { isLocked = false; return }
        switch phase {
        case .background:
            isLocked = true
        case .active:
            if isLocked { await attemptUnlock() }
        default:
            break
        }
    }

    func attemptUnlock() async {
        guard isLocked, !authenticating else { return }
        authenticating = true
        defer { authenticating = false }
        if await auth.authenticate(reason: "Desbloquea Porky para ver tus finanzas") {
            isLocked = false
        }
    }
}
