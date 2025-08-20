struct FavoriteSnapshot: Codable, Equatable, Identifiable {
    var id: String { code }
    let code: String
    let commonName: String
    let officialName: String
    let flagURL: String?
    let capital: String?
}
