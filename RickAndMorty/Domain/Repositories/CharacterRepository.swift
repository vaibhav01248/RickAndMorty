//
//  Created by Vaibhav Choudhary on 16/05/26.
//

import Foundation

public nonisolated protocol CharacterRepository: Sendable {
    /// Fetch a page of characters matching `query`. Throws `DomainError`.
    func fetchCharacters(query: CharacterQuery) async throws -> CharacterPage

    /// Resolve a list of episode URLs into Episode entities.
    /// The Rick & Morty API supports a comma-separated multi-fetch endpoint,
    /// so implementations are encouraged to batch the request.
    func fetchEpisodes(urls: [URL]) async throws -> [Episode]
}
