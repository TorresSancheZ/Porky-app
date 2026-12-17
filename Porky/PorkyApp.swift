import SwiftUI
import SwiftData
import SharedKit
import os

@main
struct PorkyApp: App {
    let container: ModelContainer
    @State private var appState = AppState()
    @State private var lock = AppLockController()

    init() {
        let signposter = PorkySignpost.signposter
        let id = signposter.makeSignpostID()
        let state = signposter.beginInterval("AppInit", id: id)
        do {
            let container = try PorkyStore.makeContainer()
            self.container = container
            PorkyStore.seedIfNeeded(context: container.mainContext)
        } catch {
            fatalError("No se pudo crear el ModelContainer: \(error)")
        }
        signposter.endInterval("AppInit", state)
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appState)
                .environment(lock)
        }
        .modelContainer(container)
    }
}
