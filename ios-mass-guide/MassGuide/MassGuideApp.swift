import SwiftUI

@main
struct MassGuideApp: App {
    @StateObject private var settings = AppSettings()
    @StateObject private var store = LectionaryStore.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(settings)
                .environmentObject(store)
        }
    }
}
