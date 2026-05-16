//
//  Created by Vaibhav Choudhary on 16/05/26.
//

import Foundation

public nonisolated protocol NetworkService: Sendable {
    func get<T: Decodable & Sendable>(_ endpoint: Endpoint, as type: T.Type) async throws -> T
}

public nonisolated struct DefaultNetworkService: NetworkService {
    private let baseURL: URL
    private let client: HTTPClient
    private let decoder: JSONDecoder

    public init(
        baseURL: URL,
        client: HTTPClient,
        decoder: JSONDecoder = DefaultNetworkService.makeDecoder()
    ) {
        self.baseURL = baseURL
        self.client = client
        self.decoder = decoder
    }

    public static func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }

    public func get<T: Decodable & Sendable>(_ endpoint: Endpoint, as type: T.Type) async throws -> T {
        guard let url = endpoint.makeURL(baseURL: baseURL) else {
            throw DomainError.unknown
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let data: Data
        let response: HTTPURLResponse
        do {
            (data, response) = try await client.data(for: request)
        } catch {
            throw Self.mapTransport(error)
        }

        switch response.statusCode {
        case 200..<300:
            do {
                return try decoder.decode(T.self, from: data)
            } catch {
                throw DomainError.decoding
            }
        case 404:
            throw DomainError.notFound
        default:
            throw DomainError.server(statusCode: response.statusCode)
        }
    }

    /// Translate URLError / generic transport failures into our small
    /// vocabulary so upper layers do not have to switch on URLError codes.
    static func mapTransport(_ error: Error) -> DomainError {
        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet,
                 .networkConnectionLost,
                 .timedOut,
                 .cannotFindHost,
                 .cannotConnectToHost,
                 .dataNotAllowed,
                 .internationalRoamingOff:
                return .offline
            default:
                return .unknown
            }
        }
        return .unknown
    }
}
