import Foundation

final class RestCountriesAPI {
    enum APIError: Error, LocalizedError {
        case badURL
        case transport
        case server(Int)
        case decoding
        
        var errorDescription: String? {
            switch self {
            case .badURL: return "Bad URL"
            case .transport: return "Network error"
            case .server(let code): return "Server error (\(code))"
            case .decoding: return "Decoding error"
            }
        }
    }
    
    private let base = URL(string: "https://restcountries.com/v3.1")!
    private let session: URLSession
    
    // Minimal fields (used when mirror requires params or to reduce payload)
    private let fields = [
        "name","flags","coatOfArms","capital","region","subregion",
        "population","languages","car","currencies","timezones","cca2","cca3"
    ]
    // Minimal set for robust fallback when the API rejects broader field lists (400/404)
    private let minimalFields = ["name", "flags", "capital", "cca2", "cca3"]
    
    init(session: URLSession = .shared) { self.session = session }
    
    /// Fetch all countries. Try without fields, then with fields if 400/404.
    func fetchAll() async throws -> [Country] {
        let plain = base.appending(path: "all")
        do {
            return try await request(plain)
        } catch let APIError.server(code) where code == 400 || code == 404 {
            let withFields = base
                .appending(path: "all")
                .appending(queryItems: [URLQueryItem(name: "fields", value: fields.joined(separator: ","))])
            do {
                return try await request(withFields)
            } catch let APIError.server(code2) where code2 == 400 || code2 == 404 {
                let minimal = base
                    .appending(path: "all")
                    .appending(queryItems: [URLQueryItem(name: "fields", value: minimalFields.joined(separator: ","))])
                return try await request(minimal)
            }
        }
    }
    
    func search(name: String) async throws -> [Country] {
        guard let encoded = name.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) else {
            throw APIError.badURL
        }
        let url = base
            .appending(path: "name")
            .appending(path: encoded)
            .appending(queryItems: [
                URLQueryItem(name: "fullText", value: "false"),
                URLQueryItem(name: "fields", value: fields.joined(separator: ","))
            ])
        return try await request(url)
    }
    
    func fetchByCode(_ code: String) async throws -> Country? {
        guard !code.isEmpty else {
            return nil
        }
        let plain = base
            .appending(path: "alpha")
            .appending(path: code)
        do {
            let result: [Country] = try await request(plain)
            return result.first
        } catch let APIError.server(status) where status == 400 || status == 404 {
            let withFields = base
                .appending(path: "alpha")
                .appending(path: code)
                .appending(queryItems: [URLQueryItem(name: "fields", value: fields.joined(separator: ","))])
            let result: [Country] = try await request(withFields)
            return result.first
        }
    }
}

private extension RestCountriesAPI {
    func request<T: Decodable>(_ url: URL) async throws -> [T] {
        var req = URLRequest(url: url)
        req.setValue("application/json", forHTTPHeaderField: "Accept")

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: req)
        } catch {
            throw APIError.transport
        }

        guard let http = response as? HTTPURLResponse else {
            throw APIError.server(-1)
        }

        print("[RestCountriesAPI] GET \(url.absoluteString) -> \(http.statusCode)")

        guard (200..<300).contains(http.statusCode) else {
            throw APIError.server(http.statusCode)
        }

        do {
            return try JSONDecoder().decode([T].self, from: data)
        } catch {
            print("[RestCountriesAPI] Response body size: \(data.count) bytes")
            throw APIError.decoding
        }
    }
}

private extension URL {
    func appending(queryItems: [URLQueryItem]) -> URL {
        guard var comps = URLComponents(url: self, resolvingAgainstBaseURL: false) else {
            return self
        }
        comps.queryItems = (comps.queryItems ?? []) + queryItems
        return comps.url ?? self
    }
}
