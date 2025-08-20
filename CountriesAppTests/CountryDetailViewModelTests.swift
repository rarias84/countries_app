import XCTest
@testable import CountriesApp

// MARK: - CountryDetailViewModelTests
@MainActor
final class CountryDetailViewModelTests: XCTestCase {
    func testToggleFavoriteUpdatesFlag() {
        let store = makeFavoritesStore()
        let countries = try! JSONDecoder().decode([Country].self, from: TestJSON.countryMinimal)
        let viewModel = CountryDetailViewModel(country: countries[0], favorites: store)
        XCTAssertFalse(viewModel.isFavorite)
        viewModel.toggleFavorite()
        XCTAssertTrue(viewModel.isFavorite)
        viewModel.toggleFavorite()
        XCTAssertFalse(viewModel.isFavorite)
    }

    func testHydrateIfNeededFetchesMissingFields() async {
        let minimal = try! JSONDecoder().decode([Country].self, from: TestJSON.countryMinimal)[0]
        let api = makeAPI(status: 200, body: TestJSON.countryFull)
        let viewModel = CountryDetailViewModel(country: minimal, favorites: makeFavoritesStore(), api: api)
        await viewModel.hydrateIfNeeded()
        XCTAssertNotNil(viewModel.country.population)
        XCTAssertEqual(viewModel.country.officialName, "Kingdom of Spain")
    }
    
    private func makeFavoritesStore() -> FavoritesStore {
        let suite = "FavoritesStoreTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return FavoritesStore(defaults: defaults)
    }
    
    private func makeAPI(status: Int = 200, body: Data) -> RestCountriesAPI {
        URLProtocolMock.handler = { request in
            let resp = HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: ["Content-Type": "application/json"])!
            return (resp, body)
        }
        let session = URLSession(configuration: .mocked())
        return RestCountriesAPI(session: session)
    }
}
