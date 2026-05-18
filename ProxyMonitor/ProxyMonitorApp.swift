import SwiftUI

@main
struct ProxyMonitorApp: App {
    @StateObject private var monitor = StatsMonitor()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(monitor)
                .background(Color(hex: "0d1117"))
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentMinSize)
        .commands {
            CommandGroup(replacing: .newItem) {}
        }

        Settings {
            SettingsView()
                .environmentObject(monitor)
        }
    }
}
