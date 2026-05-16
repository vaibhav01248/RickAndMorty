//
//  Created by Vaibhav Choudhary on 16/05/26.
//

import Foundation

public nonisolated struct Endpoint: Sendable, Equatable {
    public let path: String
    public let queryItems: [URLQueryItem]

    public init(path: String, queryItems: [URLQueryItem] = []) {
        self.path = path
        self.queryItems = queryItems
    }

    public func makeURL(baseURL: URL) -> URL? {
        var components = URLComponents(url: baseURL.appendingPathComponent(path),
                                       resolvingAgainstBaseURL: false)
        components?.queryItems = queryItems.isEmpty ? nil : queryItems
        return components?.url
    }
}

public nonisolated extension Endpoint {
    static func characters(query: CharacterQuery) -> Endpoint {
        var items: [URLQueryItem] = [
            URLQueryItem(name: "page", value: String(query.page))
        ]
        if let name = query.name {
            items.append(URLQueryItem(name: "name", value: name))
        }
        if let status = query.status {
            items.append(URLQueryItem(name: "status", value: status.rawValue))
        }
        return Endpoint(path: "character", queryItems: items)
    }

    /// Multi-fetch shortcut – the API exposes `/episode/1,2,3` to grab a
    /// specific list of episodes in a single round-trip.
    static func episodes(ids: [Int]) -> Endpoint {
        let csv = ids.map(String.init).joined(separator: ",")
        return Endpoint(path: "episode/\(csv)")
    }
}
