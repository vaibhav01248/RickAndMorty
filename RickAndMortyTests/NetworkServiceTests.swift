//
//  Created by Vaibhav Choudhary on 16/05/26.
//


import XCTest
@testable import RickAndMorty

final class NetworkServiceTests: XCTestCase {

    private let baseURL = URL(string: "https://api.example.com/")!

    // MARK: - Successful decode

    func test_get_decodesValidResponse() async throws {
        let client = MockHTTPClient()
        let body = Data(CharacterPageFixture.charactersJSON.utf8)
        client.stubAlways(.success(statusCode: 200, body: body))

        let sut = DefaultNetworkService(baseURL: baseURL, client: client)
        let response = try await sut.get(Endpoint(path: "character"), as: CharactersResponseDTO.self)

        XCTAssertEqual(response.results.count, 2)
        XCTAssertEqual(response.results.first?.id, 1)
        XCTAssertEqual(response.results.first?.name, "Rick Sanchez")
        XCTAssertEqual(response.info.pages, 42)
    }

    func test_get_constructsRequestWithEndpointPathAndQuery() async throws {
        let client = MockHTTPClient()
        client.stubAlways(.success(statusCode: 200, body: Data(CharacterPageFixture.charactersJSON.utf8)))

        let sut = DefaultNetworkService(baseURL: baseURL, client: client)
        let endpoint = Endpoint(path: "character", queryItems: [
            URLQueryItem(name: "page", value: "3"),
            URLQueryItem(name: "name", value: "rick")
        ])
        _ = try await sut.get(endpoint, as: CharactersResponseDTO.self)

        let request = try XCTUnwrap(client.receivedRequests.first)
        let url = try XCTUnwrap(request.url)
        XCTAssertEqual(url.path, "/character")
        let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        let items = Set(components?.queryItems ?? [])
        XCTAssertTrue(items.contains(URLQueryItem(name: "page", value: "3")))
        XCTAssertTrue(items.contains(URLQueryItem(name: "name", value: "rick")))
        XCTAssertEqual(request.httpMethod, "GET")
    }

    // MARK: - Error mapping

    func test_get_mapsHTTP404ToNotFound() async {
        let client = MockHTTPClient()
        client.stubAlways(.success(statusCode: 404, body: Data("{}".utf8)))
        let sut = DefaultNetworkService(baseURL: baseURL, client: client)

        await assertThrows(.notFound) {
            _ = try await sut.get(Endpoint(path: "x"), as: CharactersResponseDTO.self)
        }
    }

    func test_get_mapsHTTP500ToServerError() async {
        let client = MockHTTPClient()
        client.stubAlways(.success(statusCode: 500, body: Data()))
        let sut = DefaultNetworkService(baseURL: baseURL, client: client)

        await assertThrows(.server(statusCode: 500)) {
            _ = try await sut.get(Endpoint(path: "x"), as: CharactersResponseDTO.self)
        }
    }

    func test_get_mapsInvalidJSONToDecodingError() async {
        let client = MockHTTPClient()
        client.stubAlways(.success(statusCode: 200, body: Data("not json".utf8)))
        let sut = DefaultNetworkService(baseURL: baseURL, client: client)

        await assertThrows(.decoding) {
            _ = try await sut.get(Endpoint(path: "x"), as: CharactersResponseDTO.self)
        }
    }

    func test_get_mapsURLErrorOfflineToOffline() async {
        let client = MockHTTPClient()
        client.stubAlways(.failure(URLError(.notConnectedToInternet)))
        let sut = DefaultNetworkService(baseURL: baseURL, client: client)

        await assertThrows(.offline) {
            _ = try await sut.get(Endpoint(path: "x"), as: CharactersResponseDTO.self)
        }
    }

    func test_get_mapsUnknownTransportErrorToUnknown() async {
        let client = MockHTTPClient()
        client.stubAlways(.failure(URLError(.badURL)))
        let sut = DefaultNetworkService(baseURL: baseURL, client: client)

        await assertThrows(.unknown) {
            _ = try await sut.get(Endpoint(path: "x"), as: CharactersResponseDTO.self)
        }
    }

    // MARK: - Helpers

    private func assertThrows(
        _ expected: DomainError,
        file: StaticString = #file,
        line: UInt = #line,
        _ block: () async throws -> Void
    ) async {
        do {
            try await block()
            XCTFail("Expected to throw \(expected)", file: file, line: line)
        } catch let error as DomainError {
            XCTAssertEqual(error, expected, file: file, line: line)
        } catch {
            XCTFail("Unexpected error type: \(error)", file: file, line: line)
        }
    }
}
