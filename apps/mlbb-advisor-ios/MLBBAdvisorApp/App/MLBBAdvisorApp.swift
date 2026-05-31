import SwiftUI

@main
struct MLBBAdvisorApp: App {
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            AppShell()
                .environmentObject(store)
        }
    }
}
