import SwiftUI

@main
struct WispHeartApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .preferredColorScheme(.dark)
                .tint(.wsAccent)
        }
    }
}
