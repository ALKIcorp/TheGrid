import SwiftUI
import AppKit

@main
struct TheGridApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var appState = AppState()
    @StateObject private var settingsStore = SettingsStore()

    init() {
        // Avoid window tab indexing warnings when running as a SwiftPM executable (no bundle id).
        NSWindow.allowsAutomaticWindowTabbing = false
        // Ensure the app shows a regular window when launched from SwiftPM/Xcode.
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .environmentObject(settingsStore)
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        DispatchQueue.main.async {
            NSApplication.shared.setActivationPolicy(.regular)
            NSApplication.shared.activate(ignoringOtherApps: true)
            if NSApp.windows.isEmpty {
                let window = NSWindow(
                    contentRect: NSRect(x: 0, y: 0, width: 1100, height: 700),
                    styleMask: [.titled, .closable, .resizable, .miniaturizable],
                    backing: .buffered,
                    defer: false
                )
                window.center()
                window.title = "TheGrid"
                window.contentView = NSHostingView(rootView: RootView()
                    .environmentObject(AppState())
                    .environmentObject(SettingsStore()))
                window.makeKeyAndOrderFront(nil)
            } else {
                NSApp.windows.first?.makeKeyAndOrderFront(nil)
            }
        }
    }
}
