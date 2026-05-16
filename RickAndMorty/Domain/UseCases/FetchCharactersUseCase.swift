//
//  Created by Vaibhav Choudhary on 16/05/26.
//
import Foundation

public nonisolated protocol FetchCharactersUseCase: Sendable {
    func execute(query: CharacterQuery) async throws -> CharacterPage
}

public nonisolated struct DefaultFetchCharactersUseCase: FetchCharactersUseCase {
    private let repository: CharacterRepository

    public init(repository: CharacterRepository) {
        self.repository = repository
    }

    public func execute(query: CharacterQuery) async throws -> CharacterPage {
        // The repository already returns Domain entities. The Use Case is
        // intentionally thin here – its existence is what lets us evolve
        // business rules (e.g. ranking, dedup, A/B logic) without touching
        // the ViewModel.
        try await repository.fetchCharacters(query: query)
    }
}
