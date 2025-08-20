import Foundation

struct Country: Identifiable, Decodable, Equatable, Hashable {
    let name: Name
    let flags: Flags?
    let coatOfArms: Flags?
    let capital: [String]?
    let region: String?
    let subregion: String?
    let population: Int?
    let languages: [String: String]?
    let car: Car?
    let currencies: [String: Currency]?
    let timezones: [String]?
    let cca2: String?
    let cca3: String?

    var id: String {
        code
    }

    var code: String {
        if let cca2, !cca2.isEmpty {
            return cca2
        }
        if let cca3, !cca3.isEmpty {
            return cca3
        }
        return name.common
    }

    var capitalText: String {
        capital?.first ?? "—"
    }
    
    var commonName: String {
        name.common
    }
    
    var officialName: String {
        name.official
    }

    static func == (lhs: Country, rhs: Country) -> Bool {
        lhs.code == rhs.code
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(code)
    }
}

extension Country {
    init(snapshot: FavoriteSnapshot) {
        self.name = Name(common: snapshot.commonName, official: snapshot.officialName)
        self.flags = Flags(png: snapshot.flagURL, svg: nil)
        self.coatOfArms = nil
        self.capital = snapshot.capital.map { [$0] }
        self.region = nil
        self.subregion = nil
        self.population = nil
        self.languages = nil
        self.car = nil
        self.currencies = nil
        self.timezones = nil
        self.cca2 = snapshot.code.count == 2 ? snapshot.code : nil
        self.cca3 = snapshot.code.count == 3 ? snapshot.code : nil
    }
}

struct Name: Decodable, Equatable {
    let common: String
    let official: String
}

struct Flags: Decodable, Equatable {
    let png: String?
    let svg: String?
}

struct Car: Decodable, Equatable {
    let side: String?
}

struct Currency: Decodable, Equatable {
    let name: String?
    let symbol: String?
}
