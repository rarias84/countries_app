import XCTest
@testable import CountriesApp

// MARK: - FavoritesStoreTests
final class FavoritesStoreTests: XCTestCase {
    func testToggleFavoriteAddsAndRemoves() {
        let store = makeFavoritesStore()
        XCTAssertFalse(store.isFavorite(code: "ES"))
        store.toggleFavorite(code: "ES")
        XCTAssertTrue(store.isFavorite(code: "ES"))
        store.toggleFavorite(code: "ES")
        XCTAssertFalse(store.isFavorite(code: "ES"))
    }

    func testSnapshotIsSavedWhenProvided() {
        let store = makeFavoritesStore()
        let countries = try! JSONDecoder().decode([Country].self, from: TestJSON.countryMinimal)
        let spain = countries[0]
        store.setFavorite(true, code: spain.code, country: spain)
        XCTAssertNotNil(store.snapshot(for: spain.code))
        store.setFavorite(false, code: spain.code)
        XCTAssertNil(store.snapshot(for: spain.code))
    }
    
    private func makeFavoritesStore() -> FavoritesStore {
        let suite = "FavoritesStoreTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return FavoritesStore(defaults: defaults)
    }
}

