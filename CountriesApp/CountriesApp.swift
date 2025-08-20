import SwiftUI

@main
struct CountriesApp: App {
    @StateObject private var favoritesStore = FavoritesStore()

    var body: some Scene {
        WindowGroup {
            TabView {
                CountriesListScreen(mode: .all)
                    .tabItem {
                        Label("Overview", systemImage: "star")
                    }

                CountriesListScreen(mode: .favorites)
                    .tabItem {
                        Label("Favorites", systemImage: "bookmark")
                    }
            }
            .environmentObject(favoritesStore)
        }
    }
}
