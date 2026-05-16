//
//  Created by Vaibhav Choudhary on 16/05/26.
//

import Foundation

public nonisolated enum DomainError: Error, Equatable, Sendable {
    /// No network connection / request could not reach the server.
    case offline
    /// Server reachable but returned a non-success status (>=400).
    case server(statusCode: Int)
    /// Response body could not be decoded into the expected DTO.
    case decoding
    /// The requested resource was not found (HTTP 404).
    /// The Rick & Morty API uses 404 on empty search results, so the
    /// presentation layer treats this case specifically.
    case notFound
    /// Anything else we did not anticipate.
    case unknown
}

public extension DomainError {
    var userMessage: String {
        switch self {
        case .offline:
            return "You appear to be offline. Check your connection and try again."
        case .server(let code):
            return "The server returned an error (\(code)). Please try again later."
        case .decoding:
            return "We received an unexpected response. Please try again."
        case .notFound:
            return "No results found."
        case .unknown:
            return "Something went wrong. Please try again."
        }
    }
}
