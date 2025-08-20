import SwiftUI
import Foundation

@MainActor
final class CountriesViewModel: ObservableObject {
    enum Mode {
        case all, favorites
    }

    @Published private(set) var countries: [Country] = []
    @Published var searchText: String = ""
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var errorMessage: String?

    private let api: RestCountriesAPI
    private var favorites: FavoritesStore

    init(api: RestCountriesAPI = RestCountriesAPI(), favorites: FavoritesStore) {
        self.api = api
        self.favorites = favorites
    }

    func updateFavorites(_ store: FavoritesStore) {
        self.favorites = store
    }

    /// Load initial content (all countries).
    func loadAll() async {
        await fetchAll()
    }

    /// React to search text changes from the UI. Call after debouncing and length >= 2.
    func performSearchIfNeeded() async {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.count >= 2 {
            await search(by: query)
        } else {
            await fetchAll()
        }
    }

    func filteredForFavorites(_ mode: Mode) -> [Country] {
        if mode == .favorites {
            return countries.filter { favorites.isFavorite(code: $0.code) }
        } else {
            return countries
        }
    }

    func isFavorite(_ country: Country) -> Bool {
        favorites.isFavorite(code: country.code)
    }
}

private extension CountriesViewModel {
    func fetchAll() async {
        isLoading = true
        errorMessage = nil
        do {
            countries = try await api.fetchAll().sorted { $0.commonName < $1.commonName }
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? "Unknown error"
        }
        isLoading = false
    }

    func search(by name: String) async {
        isLoading = true
        errorMessage = nil
        do {
            countries = try await api.search(name: name).sorted { $0.commonName < $1.commonName }
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? "Unknown error"
        }
        isLoading = false
    }
}
