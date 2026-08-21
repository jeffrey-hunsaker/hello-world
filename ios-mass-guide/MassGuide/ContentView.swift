import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Sundays", systemImage: "calendar") }

            MassWalkthroughView(sunday: LiturgicalCalendar.describe(sunday: Date()))
                .tabItem { Label("Order of Mass", systemImage: "book.closed") }

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AppSettings())
        .environmentObject(LectionaryStore.shared)
}
