//
//  Created by Vaibhav Choudhary on 16/05/26.
//


import XCTest
@testable import RickAndMorty

@MainActor
final class CharacterListViewModelTests: XCTestCase {

    // MARK: - Initial load

    func test_onAppear_loadsFirstPageAndPublishesLoadedItems() async {
        let repo = MockCharacterRepository()
        repo.fetchCharactersHandler = { @Sendable query in
            XCTAssertEqual(query.page, 1)
            XCTAssertNil(query.name)
            XCTAssertNil(query.status)
            return CharacterPageFixture.make(ids: 1...3, currentPage: 1, totalPages: 5)
        }
        let sut = makeSUT(repository: repo)

        await sut.onAppear()

        guard case .loaded(let items) = sut.state else {
            return XCTFail("Expected .loaded, got \(sut.state)")
        }
        XCTAssertEqual(items.count, 3)
        XCTAssertEqual(items.map(\.id), [1, 2, 3])
        XCTAssertEqual(repo.receivedQueries.count, 1)
    }

    func test_onAppear_whenRepositoryFails_publishesFailedState() async {
        let repo = MockCharacterRepository()
        repo.fetchCharactersHandler = { @Sendable _ in throw DomainError.offline }
        let sut = makeSUT(repository: repo)

        await sut.onAppear()

        guard case .failed(let message) = sut.state else {
            return XCTFail("Expected .failed, got \(sut.state)")
        }
        XCTAssertEqual(message, DomainError.offline.userMessage)
    }

    func test_onAppear_whenRepositoryReturnsEmpty_publishesEmptyState() async {
        let repo = MockCharacterRepository()
        repo.fetchCharactersHandler = { @Sendable _ in
            CharacterPage(characters: [], currentPage: 1, totalPages: 1)
        }
        let sut = makeSUT(repository: repo)

        await sut.onAppear()

        guard case .empty = sut.state else {
            return XCTFail("Expected .empty, got \(sut.state)")
        }
    }

    // MARK: - Pagination

    func test_onItemAppear_nearEnd_loadsNextPage_andAppendsItems() async {
        let repo = MockCharacterRepository()
        repo.fetchCharactersHandler = { @Sendable query in
            switch query.page {
            case 1: return await CharacterPageFixture.make(ids: 1...10, currentPage: 1, totalPages: 3)
            case 2: return await CharacterPageFixture.make(ids: 11...20, currentPage: 2, totalPages: 3)
            default: return CharacterPage(characters: [], currentPage: query.page, totalPages: 3)
            }
        }
        let sut = makeSUT(repository: repo)

        await sut.onAppear()
        guard case .loaded(let firstPageItems) = sut.state else {
            return XCTFail("Expected loaded")
        }
        XCTAssertEqual(firstPageItems.count, 10)

        // Triggering on the very last item must request page 2.
        await sut.onItemAppear(firstPageItems.last!)

        guard case .loaded(let merged) = sut.state else {
            return XCTFail("Expected loaded after pagination")
        }
        XCTAssertEqual(merged.count, 20)
        XCTAssertEqual(merged.map(\.id), Array(1...20))
        XCTAssertEqual(repo.receivedQueries.map(\.page), [1, 2])
    }

    func test_onItemAppear_doesNotPaginate_whenAtLastPage() async {
        let repo = MockCharacterRepository()
        repo.fetchCharactersHandler = { @Sendable query in
            await CharacterPageFixture.make(ids: 1...5, currentPage: 1, totalPages: 1)
        }
        let sut = makeSUT(repository: repo)

        await sut.onAppear()
        guard case .loaded(let items) = sut.state else { return XCTFail("Expected loaded") }

        await sut.onItemAppear(items.last!)
        await sut.onItemAppear(items.last!)

        XCTAssertEqual(repo.receivedQueries.count, 1, "No pagination requests expected when totalPages == currentPage")
    }

    // MARK: - Search

    func test_onSearchTextChange_debouncesAndQueriesWithName() async {
        let repo = MockCharacterRepository()
        repo.fetchCharactersHandler = { @Sendable query in
            await CharacterPageFixture.make(ids: 1...2, currentPage: 1, totalPages: 1)
        }
        // Use a tiny debounce so the test runs quickly.
        let sut = makeSUT(repository: repo, searchDebounce: .milliseconds(20))

        await sut.onAppear()

        // Rapid changes should result in only one extra request.
        sut.onSearchTextChange("R")
        sut.onSearchTextChange("Ri")
        sut.onSearchTextChange("Ric")
        sut.onSearchTextChange("Rick")

        try? await Task.sleep(for: .milliseconds(120))

        XCTAssertEqual(repo.receivedQueries.count, 2)
        XCTAssertEqual(repo.receivedQueries.last?.name, "Rick")
    }

    func test_onStatusFilterChange_reloadsWithStatus() async {
        let repo = MockCharacterRepository()
        repo.fetchCharactersHandler = { @Sendable query in
            await CharacterPageFixture.make(ids: 1...2, currentPage: 1, totalPages: 1)
        }
        let sut = makeSUT(repository: repo)

        await sut.onAppear()
        sut.onStatusFilterChange(.dead)

        // Yield once so the task spawned by the ViewModel runs.
        await Task.yield()
        try? await Task.sleep(for: .milliseconds(20))

        XCTAssertEqual(repo.receivedQueries.last?.status, .dead)
    }

    // MARK: - Helpers

    private func makeSUT(
        repository: MockCharacterRepository,
        favorites: MockFavoritesRepository = MockFavoritesRepository(),
        searchDebounce: Duration = .milliseconds(50)
    ) -> CharacterListViewModel {
        CharacterListViewModel(
            fetchCharacters: DefaultFetchCharactersUseCase(repository: repository),
            toggleFavorite: DefaultToggleFavoriteUseCase(favorites: favorites),
            observeFavorites: DefaultObserveFavoritesUseCase(favorites: favorites),
            searchDebounce: searchDebounce
        )
    }
}
