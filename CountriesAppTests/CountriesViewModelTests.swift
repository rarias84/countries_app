import XCTest
@testable import CountriesApp

// MARK: - CountriesViewModelTests
@MainActor
final class CountriesViewModelTests: XCTestCase {
    func testLoadAllSortsByCommonName() async {
        let api = makeAPI(status: 200, body: TestJSON.countryFull)
        let viewModel = CountriesViewModel(api: api, favorites: makeFavoritesStore())
        await viewModel.loadAll()
        XCTAssertEqual(viewModel.countries.count, 1)
        XCTAssertEqual(viewModel.countries.first?.commonName, "Spain")
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
    }

    func testSearchUpdatesList() async {
        let api = makeAPI(status: 200, body: TestJSON.countryFull)
        let viewModel = CountriesViewModel(api: api, favorites: makeFavoritesStore())
        viewModel.searchText = "Sp"
        await viewModel.performSearchIfNeeded()
        XCTAssertEqual(viewModel.countries.first?.code, "ES")
    }

    func testFavoritesFilter() async {
        let api = makeAPI(status: 200, body: TestJSON.countryFull)
        let store = makeFavoritesStore()
        let viewModel = CountriesViewModel(api: api, favorites: store)
        await viewModel.loadAll()
        let all = viewModel.filteredForFavorites(.all)
        XCTAssertEqual(all.count, 1)
        let noneFavs = viewModel.filteredForFavorites(.favorites)
        XCTAssertEqual(noneFavs.count, 0)
        store.setFavorite(true, code: "ES")
        let someFavs = viewModel.filteredForFavorites(.favorites)
        XCTAssertEqual(someFavs.count, 1)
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
