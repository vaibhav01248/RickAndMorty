//
//  Created by Vaibhav Choudhary on 16/05/26.
//


import XCTest
@testable import RickAndMorty

final class FetchCharactersUseCaseTests: XCTestCase {

    func test_execute_forwardsQueryToRepositoryAndReturnsResult() async throws {
        let repo = MockCharacterRepository()
        let expected = CharacterPageFixture.make(ids: 1...4, currentPage: 2, totalPages: 5)
        repo.fetchCharactersHandler = { @Sendable _ in expected }

        let sut = DefaultFetchCharactersUseCase(repository: repo)

        let query = CharacterQuery(page: 2, name: "rick", status: .alive)
        let result = try await sut.execute(query: query)

        XCTAssertEqual(result, expected)
        XCTAssertEqual(repo.receivedQueries.count, 1)
        XCTAssertEqual(repo.receivedQueries.first?.page, 2)
        XCTAssertEqual(repo.receivedQueries.first?.name, "rick")
        XCTAssertEqual(repo.receivedQueries.first?.status, .alive)
    }

    func test_execute_propagatesDomainErrors() async {
        let repo = MockCharacterRepository()
        repo.fetchCharactersHandler = { @Sendable _ in throw DomainError.offline }
        let sut = DefaultFetchCharactersUseCase(repository: repo)

        do {
            _ = try await sut.execute(query: CharacterQuery())
            XCTFail("Expected error")
        } catch let error as DomainError {
            XCTAssertEqual(error, .offline)
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }

    func test_query_trimsBlankSearchTextToNil() {
        XCTAssertNil(CharacterQuery(name: "   ").name)
        XCTAssertNil(CharacterQuery(name: "").name)
        XCTAssertEqual(CharacterQuery(name: "  rick ").name, "rick")
    }
}
