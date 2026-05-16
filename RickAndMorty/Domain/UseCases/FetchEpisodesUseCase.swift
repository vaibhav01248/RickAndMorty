//
//  Created by Vaibhav Choudhary on 16/05/26.
//

import Foundation

public nonisolated protocol FetchEpisodesUseCase: Sendable {
    func execute(urls: [URL]) async throws -> [Episode]
}

public nonisolated struct DefaultFetchEpisodesUseCase: FetchEpisodesUseCase {
    private let repository: CharacterRepository

    public init(repository: CharacterRepository) {
        self.repository = repository
    }

    public func execute(urls: [URL]) async throws -> [Episode] {
        guard !urls.isEmpty else { return [] }
        let episodes = try await repository.fetchEpisodes(urls: urls)
        // Stable display order: by episode id ascending.
        return episodes.sorted { $0.id < $1.id }
    }
}
