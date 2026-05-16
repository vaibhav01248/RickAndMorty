//
//  Created by Vaibhav Choudhary on 16/05/26.
//
import Foundation

public nonisolated final class DefaultCharacterRepository: CharacterRepository {
    private let network: NetworkService
    private let cache: CharacterCache?

    init(network: NetworkService, cache: CharacterCache? = nil) {
        self.network = network
        self.cache = cache
    }

    public convenience init(network: NetworkService) {
        self.init(network: network, cache: nil)
    }

    public func fetchCharacters(query: CharacterQuery) async throws -> CharacterPage {
        let endpoint = Endpoint.characters(query: query)
        do {
            let response = try await network.get(endpoint, as: CharactersResponseDTO.self)
            let page = CharacterMapper.map(response, requestedPage: query.page)

            if shouldCache(query: query) {
                await cache?.save(page)
            }
            return page
        } catch let error as DomainError {
            // For the canonical "page 1, no filters" request, fall back to
            // cached data when offline so the app is usable without a
            // connection.
            if error == .offline, shouldCache(query: query),
               let cached = await cache?.load() {
                return cached
            }
            throw error
        } catch {
            throw DomainError.unknown
        }
    }

    public func fetchEpisodes(urls: [URL]) async throws -> [Episode] {
        let ids = urls.compactMap { url -> Int? in
            // Episode URLs end in "/episode/<id>".
            Int(url.lastPathComponent)
        }
        guard !ids.isEmpty else { return [] }

        let endpoint = Endpoint.episodes(ids: ids)

        // The Rick & Morty API returns a single object when only one id is
        // supplied, and an array otherwise. We try the array first, then
        // fall back to decoding a single DTO so the caller always gets [Episode].
        if ids.count == 1 {
            let dto = try await network.get(endpoint, as: EpisodeDTO.self)
            return [EpisodeMapper.map(dto)]
        } else {
            let dtos = try await network.get(endpoint, as: [EpisodeDTO].self)
            return dtos.map(EpisodeMapper.map)
        }
    }

    /// Only the canonical "first page, no filter, no status" response is
    /// cached. Caching every filter combo gets messy fast and offers little
    /// value for this app.
    private func shouldCache(query: CharacterQuery) -> Bool {
        query.page == 1 && query.name == nil && query.status == nil
    }
}
