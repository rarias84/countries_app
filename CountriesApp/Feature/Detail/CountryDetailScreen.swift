import SwiftUI

struct CountryDetailScreen: View {
    @EnvironmentObject private var favorites: FavoritesStore
    @StateObject private var viewModel: CountryDetailViewModel

    init(country: Country) {
        _viewModel = StateObject(wrappedValue: CountryDetailViewModel(country: country, favorites: FavoritesStore()))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                infoGrid
            }
            .padding()
        }
        .navigationTitle(viewModel.country.commonName)
        .toolbar {
            Button(action: { viewModel.toggleFavorite() }) {
                Image(systemName: viewModel.isFavorite ? "bookmark.fill" : "bookmark")
            }
        }
        .onAppear {
            viewModel.updateFavorites(favorites)
        }
        .task {
            await viewModel.hydrateIfNeeded()
        }
    }

    @ViewBuilder
    private var header: some View {
        HStack(spacing: 16) {
            AsyncImage(url: URL(string: viewModel.country.flags?.png ?? viewModel.country.flags?.svg ?? "")) { phase in
                switch phase {
                case .empty:
                    Color.gray
                        .opacity(0.2)
                case .success(let img):
                    img
                        .resizable()
                        .scaledToFill()
                case .failure:
                    Color.gray
                        .opacity(0.2)
                        .overlay(Image(systemName: "photo"))
                @unknown default:
                    Color.gray
                        .opacity(0.2)
                }
            }
            .frame(width: 72, height: 48)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.country.commonName)
                    .font(.title2)
                    .bold()
                Text(viewModel.country.officialName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(viewModel.country.capitalText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
    }

    @ViewBuilder
    private var infoGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            LabeledValue("Population", value: viewModel.country.population.map { NumberFormatter.decimal.string(from: $0 as NSNumber) ?? "—" } ?? "—")
            LabeledValue("Languages", value: (viewModel.country.languages?.values.sorted().joined(separator: ", ")) ?? "—")
            LabeledValue("Car Driver Side", value: (viewModel.country.car?.side?.uppercased() == "RIGHT") ? "Right" : "Left")
            LabeledValue("Currencies", value: currenciesText(viewModel.country.currencies))
            LabeledValue("Region", value: viewModel.country.region ?? "—")
            LabeledValue("Subregion", value: viewModel.country.subregion ?? "—")
            LabeledValue("Timezone(s)", value: viewModel.country.timezones?.joined(separator: ", ") ?? "—")
        }
    }

    private func currenciesText(_ dict: [String: Currency]?) -> String {
        guard let dict, !dict.isEmpty else {
            return "—"
        }
        let parts = dict.keys.sorted().compactMap { code -> String? in
            let c = dict[code]
            let name = c?.name ?? ""
            let sym = c?.symbol ?? ""
            if name.isEmpty && sym.isEmpty {
                return nil
            }
            if sym.isEmpty {
                return "\(code) (\(name))"
            } else {
                return "\(code) (\(name) \(sym))"
            }
        }
        return parts.joined(separator: ", ")
    }
}

private struct LabeledValue: View {
    let title: String
    let value: String
    
    init(_ title: String, value: String) {
        self.title = title; self.value = value
    }
    
    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.body)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 4)
    }
}
