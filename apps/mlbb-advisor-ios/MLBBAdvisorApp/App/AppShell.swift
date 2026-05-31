import SwiftUI

struct AppShell: View {
    var body: some View {
        TabView {
            DraftView()
                .tabItem { Label("Draft", systemImage: "shield.lefthalf.filled") }

            ItemsView()
                .tabItem { Label("Items", systemImage: "bag.fill") }

            MetaView()
                .tabItem { Label("Meta", systemImage: "chart.bar.xaxis") }

            LibraryView()
                .tabItem { Label("Library", systemImage: "books.vertical.fill") }
        }
        .tint(.cyan)
    }
}
