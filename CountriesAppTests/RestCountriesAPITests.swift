import XCTest
@testable import CountriesApp

// MARK: - RestCountriesAPITests
final class RestCountriesAPITests: XCTestCase {
    func testFetchAllSuccess() async throws {
        let api = makeAPI(status: 200, body: TestJSON.countryFull)
        let countries = try await api.fetchAll()
        XCTAssertEqual(countries.count, 1)
        XCTAssertEqual(countries.first?.commonName, "Spain")
    }

    func testFetchAllFallsBackToFieldsOn400() async throws {
        // First call 400, then succeed with minimal
        var first = true
        URLProtocolMock.handler = { request in
            if first {
                first = false
                let resp = HTTPURLResponse(url: request.url!, statusCode: 400, httpVersion: nil, headerFields: nil)!
                return (resp, Data())
            } else {
                let resp = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: ["Content-Type": "application/json"])!
                return (resp, TestJSON.countryMinimal)
            }
        }
        let session = URLSession(configuration: .mocked())
        let api = RestCountriesAPI(session: session)
        let countries = try await api.fetchAll()
        XCTAssertEqual(countries.first?.code, "ES")
    }

    func testFetchByCodeSuccess() async throws {
        let api = makeAPI(status: 200, body: TestJSON.countryFull)
        let country = try await api.fetchByCode("ES")
        XCTAssertEqual(country?.officialName, "Kingdom of Spain")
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
