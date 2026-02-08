import SwiftUI

@main
struct TheGridApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var settingsStore = SettingsStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .environmentObject(settingsStore)
        }
    }
}
