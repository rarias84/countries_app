import SwiftUI

struct CountriesListScreen: View {
    @EnvironmentObject private var favorites: FavoritesStore
    @StateObject private var viewModel: CountriesViewModel

    private let mode: CountriesViewModel.Mode

    init(mode: CountriesViewModel.Mode) {
        self.mode = mode
        _viewModel = StateObject(wrappedValue: CountriesViewModel(favorites: FavoritesStore()))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if mode == .all {
                    SearchBar(text: $viewModel.searchText, onDebouncedCommit: {
                        await viewModel.performSearchIfNeeded()
                    })
                    .padding(.horizontal)
                    .padding(.top, 8)
                }

                content
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .navigationTitle(mode == .all ? "Countries" : "Favorites")
            .task {
                if mode == .all {
                    await viewModel.loadAll()
                }
            }
            .onAppear {
                viewModel.updateFavorites(favorites)
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading && mode == .all {
            ListPlaceholder()
        } else if let message = viewModel.errorMessage, mode == .all {
            VStack {
                Spacer()
                ErrorState(message: message) {
                    await viewModel.performSearchIfNeeded()
                }
                Spacer()
            }
        } else {
            let items: [Country] = {
                if mode == .favorites {
                    let codes = Array(favorites.favorites)
                    let map = Dictionary(uniqueKeysWithValues: viewModel.countries.map { ($0.code, $0) })
                    return codes.compactMap { code in
                        if let full = map[code] {
                            return full
                        } else if let snap = favorites.snapshot(for: code) {
                            return Country(snapshot: snap)
                        } else {
                            return nil
                        }
                    }
                    .sorted { $0.commonName < $1.commonName }
                } else {
                    return viewModel.filteredForFavorites(.all)
                }
            }()

            if mode == .favorites && items.isEmpty {
                VStack(spacing: 8) {
                    Spacer()
                    Image(systemName: "bookmark")
                        .font(.largeTitle)
                    Text("No favorites yet")
                        .font(.headline)
                    Text("Add countries to favorites from the detail screen.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
            } else {
                List(items) { country in
                    NavigationLink {
                        CountryDetailScreen(country: country)
                            .environmentObject(favorites)
                    } label: {
                        CountryRow(country: country, isFavorite: favorites.isFavorite(code: country.code))
                    }
                }
                .listStyle(.plain)
            }
        }
    }
}
