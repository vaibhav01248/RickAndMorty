//
//  MockCharacterRepository.swift
//  RickAndMortyTests
//

import Foundation
@testable import RickAndMorty

final class MockCharacterRepository: CharacterRepository, @unchecked Sendable {

    private let lock = NSLock()
    private(set) var receivedQueries: [CharacterQuery] = []
    private(set) var receivedEpisodeURLs: [[URL]] = []

    var fetchCharactersHandler: (@Sendable (CharacterQuery) async throws -> CharacterPage)?
    var fetchEpisodesHandler: (@Sendable ([URL]) async throws -> [Episode])?

    func fetchCharacters(query: CharacterQuery) async throws -> CharacterPage {
        lock.lock()
        receivedQueries.append(query)
        let handler = fetchCharactersHandler
        lock.unlock()

        guard let handler else { throw DomainError.unknown }
        return try await handler(query)
    }

    func fetchEpisodes(urls: [URL]) async throws -> [Episode] {
        lock.lock()
        receivedEpisodeURLs.append(urls)
        let handler = fetchEpisodesHandler
        lock.unlock()

        guard let handler else { return [] }
        return try await handler(urls)
    }
}

extension Character {
    /// Convenience builder for tests so individual cases stay readable.
    static func fixture(
        id: Int = 1,
        name: String = "Rick Sanchez",
        status: CharacterStatus = .alive,
        species: String = "Human",
        type: String = "",
        gender: String = "Male",
        episodeURLs: [URL] = []
    ) -> Character {
        Character(
            id: id, name: name, status: status,
            species: species, type: type, gender: gender,
            origin: Location(name: "Earth", url: nil),
            location: Location(name: "Earth", url: nil),
            imageURL: URL(string: "https://example.com/\(id).png"),
            episodeURLs: episodeURLs
        )
    }
}
