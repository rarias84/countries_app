import Foundation

enum TestJSON {
    static let countryMinimal = """
    [{
      "name": {"common": "Spain", "official": "Kingdom of Spain"},
      "flags": {"png": "https://flagcdn.com/w320/es.png"},
      "capital": ["Madrid"],
      "cca2": "ES",
      "cca3": "ESP"
    }]
    """.data(using: .utf8)!

    static let countryFull = """
    [{
      "name": {"common": "Spain", "official": "Kingdom of Spain"},
      "flags": {"png": "https://flagcdn.com/w320/es.png"},
      "capital": ["Madrid"],
      "region": "Europe",
      "subregion": "Southern Europe",
      "population": 47351567,
      "languages": {"spa": "Spanish"},
      "car": {"side": "right"},
      "currencies": {"EUR": {"name": "Euro", "symbol": "€"}},
      "timezones": ["UTC+01:00"],
      "cca2": "ES",
      "cca3": "ESP"
    }]
    """.data(using: .utf8)!
}
