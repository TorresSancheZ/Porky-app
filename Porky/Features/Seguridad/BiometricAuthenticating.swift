import Foundation
import LocalAuthentication

/// Aísla LocalAuthentication para poder mockear el bloqueo en el futuro.
// Sendable: se almacena en el @MainActor AppLockController y cruza el límite de aislamiento
// al llamar a `authenticate` (Swift 6 lo exige). El conformador real es un struct sin estado.
protocol BiometricAuthenticating: Sendable {
    func canEvaluate() -> Bool
    func authenticate(reason: String) async -> Bool
}

struct LABiometricAuth: BiometricAuthenticating {
    /// `deviceOwnerAuthentication` = Face ID con respaldo del código del dispositivo.
    func canEvaluate() -> Bool {
        LAContext().canEvaluatePolicy(.deviceOwnerAuthentication, error: nil)
    }

    func authenticate(reason: String) async -> Bool {
        let context = LAContext()
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: nil) else { return false }
        do {
            return try await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason)
        } catch {
            return false
        }
    }
}
