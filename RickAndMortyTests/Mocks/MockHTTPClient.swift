//
//  MockHTTPClient.swift
//  RickAndMortyTests
//
//  In-memory HTTPClient for testing the data layer without URLSession.
//  Use `stub` to seed deterministic responses keyed on URL or substring.
//

import Foundation
@testable import RickAndMorty

final class MockHTTPClient: HTTPClient, @unchecked Sendable {

    enum Stub {
        case success(statusCode: Int, body: Data)
        case failure(Error)
    }

    private let lock = NSLock()
    private var matchers: [(predicate: @Sendable (URLRequest) -> Bool, stub: Stub)] = []
    private(set) var receivedRequests: [URLRequest] = []

    func stub(when predicate: @escaping @Sendable (URLRequest) -> Bool, with stub: Stub) {
        lock.lock(); defer { lock.unlock() }
        matchers.append((predicate, stub))
    }

    func stubAlways(_ stub: Stub) {
        self.stub(when: { _ in true }, with: stub)
    }

    func data(for request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        lock.lock()
        receivedRequests.append(request)
        let stub = matchers.first { $0.predicate(request) }?.stub
        lock.unlock()

        guard let stub else {
            throw URLError(.unsupportedURL)
        }
        switch stub {
        case .success(let code, let body):
            let response = HTTPURLResponse(
                url: request.url ?? URL(string: "about:blank")!,
                statusCode: code,
                httpVersion: "HTTP/1.1",
                headerFields: nil
            )!
            return (body, response)
        case .failure(let error):
            throw error
        }
    }
}
