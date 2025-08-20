import Foundation

final class FavoritesStore: ObservableObject {
    @Published private(set) var favorites: Set<String>
    @Published private(set) var snapshots: [String: FavoriteSnapshot]

    private let key = "favoriteCountries"
    private let snapshotsKey = "favoriteCountrySnapshots"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        if let saved = defaults.array(forKey: key) as? [String] {
            favorites = Set(saved)
        } else if let data = defaults.data(forKey: key), let decoded = try? JSONDecoder().decode(Set<String>.self, from: data) {
            favorites = decoded
        } else {
            favorites = []
        }

        if let data = defaults.data(forKey: snapshotsKey), let decoded = try? JSONDecoder().decode([String: FavoriteSnapshot].self, from: data) {
            snapshots = decoded
        } else {
            snapshots = [:]
        }
    }

    func isFavorite(code: String) -> Bool {
        favorites.contains(code)
    }

    /// Toggle favorite and keep snapshots in sync.
    func toggleFavorite(code: String, country: Country? = nil) {
        if favorites.contains(code) {
            favorites.remove(code)
            snapshots.removeValue(forKey: code)
        } else {
            favorites.insert(code)
            if let c = country {
                saveSnapshot(from: c)
            }
        }
        persist()
    }

    /// Set favorite explicitly and keep snapshots in sync.
    func setFavorite(_ on: Bool, code: String, country: Country? = nil) {
        if on {
            favorites.insert(code)
            if let c = country {
                saveSnapshot(from: c)
            }
        } else {
            favorites.remove(code)
            snapshots.removeValue(forKey: code)
        }
        persist()
    }

    func snapshot(for code: String) -> FavoriteSnapshot? {
        snapshots[code]
    }
}

private extension FavoritesStore {
    func saveSnapshot(from country: Country) {
        let snap = FavoriteSnapshot(
            code: country.code,
            commonName: country.commonName,
            officialName: country.officialName,
            flagURL: country.flags?.png ?? country.flags?.svg,
            capital: country.capital?.first
        )
        snapshots[country.code] = snap
    }

    func persist() {
        defaults.set(Array(favorites), forKey: key)
        if let data = try? JSONEncoder().encode(snapshots) {
            defaults.set(data, forKey: snapshotsKey)
        }
    }
}
