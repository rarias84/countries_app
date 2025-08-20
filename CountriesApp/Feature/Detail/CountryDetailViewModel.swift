import Foundation

@MainActor
final class CountryDetailViewModel: ObservableObject {
    @Published private(set) var country: Country
    @Published private(set) var isFavorite: Bool

    private var favorites: FavoritesStore
    private let api: RestCountriesAPI

    init(country: Country, favorites: FavoritesStore, api: RestCountriesAPI = RestCountriesAPI()) {
        self.country = country
        self.favorites = favorites
        self.api = api
        self.isFavorite = favorites.isFavorite(code: country.code)
    }

    /// Toggle favorite and snapshot the country when turning it on.
    func toggleFavorite() {
        favorites.toggleFavorite(code: country.code, country: country)
        isFavorite = favorites.isFavorite(code: country.code)
    }

    /// Keep VM in sync with the environment store across tabs.
    func updateFavorites(_ store: FavoritesStore) {
        self.favorites = store
        self.isFavorite = store.isFavorite(code: country.code)
    }

    /// Load full details if this instance was built from a snapshot and lacks data.
    func hydrateIfNeeded() async {
        let looksPartial = country.population == nil || country.currencies == nil || country.languages == nil || country.region == nil || country.timezones == nil
        guard looksPartial else {
            return
        }
        do {
            if let fresh = try await api.fetchByCode(country.code) {
                self.country = fresh
            }
        } catch {}
    }
}
