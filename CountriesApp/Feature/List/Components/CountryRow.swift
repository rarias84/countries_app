import SwiftUI

struct CountryRow: View {
    let country: Country
    let isFavorite: Bool

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            FlagView(urlString: country.flags?.png ?? country.flags?.svg)
                .frame(width: 56, height: 36)
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(country.commonName).font(.headline)
                Text(country.officialName).font(.subheadline).foregroundStyle(.secondary)
                Text(country.capitalText).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            if isFavorite { Image(systemName: "bookmark.fill").foregroundStyle(.blue) }
        }
        .padding(.vertical, 6)
    }
}
