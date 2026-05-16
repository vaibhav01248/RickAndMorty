//
//  Created by Vaibhav Choudhary on 16/05/26.
//

import Foundation
import Combine

@MainActor
final class CharacterListViewModel: ObservableObject {

    // MARK: - View State

    enum State: Equatable {
        case idle
        case loading                 // first-page spinner / skeleton
        case loaded(items: [CharacterListItem])
        case empty(message: String)  // search returned nothing
        case failed(message: String)
    }

    @Published private(set) var state: State = .idle
    @Published private(set) var isLoadingNextPage = false
    @Published private(set) var favorites: Set<Int> = []
    @Published var searchText: String = ""
    @Published var statusFilter: CharacterStatus?

    /// Full domain entities, indexed by id, so the View can resolve a
    /// row tap into a complete `Character` for the detail screen without
    /// re-fetching it.
    private(set) var charactersByID: [Int: Character] = [:]

    // MARK: - Dependencies (injected, no singletons)

    private let fetchCharacters: FetchCharactersUseCase
    private let toggleFavorite: ToggleFavoriteUseCase
    private let observeFavorites: ObserveFavoritesUseCase
    private let searchDebounce: Duration

    // MARK: - Pagination state

    private var currentPage: Int = 1
    private var totalPages: Int = 1
    private var loadedItems: [CharacterListItem] = []
    private var loadTask: Task<Void, Never>?
    private var searchDebounceTask: Task<Void, Never>?
    private var favoritesObservationTask: Task<Void, Never>?

    init(
        fetchCharacters: FetchCharactersUseCase,
        toggleFavorite: ToggleFavoriteUseCase,
        observeFavorites: ObserveFavoritesUseCase,
        searchDebounce: Duration = .milliseconds(350)
    ) {
        self.fetchCharacters = fetchCharacters
        self.toggleFavorite = toggleFavorite
        self.observeFavorites = observeFavorites
        self.searchDebounce = searchDebounce
    }

    deinit {
        loadTask?.cancel()
        searchDebounceTask?.cancel()
        favoritesObservationTask?.cancel()
    }

    // MARK: - Inputs

    /// Called from the View's `.task` modifier exactly once.
    func onAppear() async {
        // Avoid kicking off a second initial load if the View re-appears.
        guard case .idle = state else { return }
        startObservingFavorites()
        await loadFirstPage()
    }

    func onSearchTextChange(_ text: String) {
        searchText = text
        searchDebounceTask?.cancel()
        searchDebounceTask = Task { [weak self, debounce = searchDebounce] in
            try? await Task.sleep(for: debounce)
            guard !Task.isCancelled else { return }
            await self?.applyFilters()
        }
    }

    func onStatusFilterChange(_ status: CharacterStatus?) {
        statusFilter = status
        Task { await applyFilters() }
    }

    func retry() async {
        await loadFirstPage()
    }

    /// Called by the row that's about to appear.
    /// Triggers the next page when we're close to the bottom.
    func onItemAppear(_ item: CharacterListItem) async {
        guard case .loaded(let items) = state else { return }
        let triggerIndex = max(items.count - 5, 0)
        guard let index = items.firstIndex(where: { $0.id == item.id }),
              index >= triggerIndex else { return }
        await loadNextPageIfNeeded()
    }

    func toggleFavorite(for id: Int) {
        Task {
            await toggleFavorite.execute(characterID: id)
        }
    }

    // MARK: - Loading

    private func startObservingFavorites() {
        favoritesObservationTask?.cancel()
        favoritesObservationTask = Task { [weak self] in
            guard let self else { return }
            let stream = self.observeFavorites.stream()
            for await ids in stream {
                guard !Task.isCancelled else { return }
                self.favorites = ids
                self.refreshFavoriteFlags()
            }
        }
    }

    private func refreshFavoriteFlags() {
        loadedItems = loadedItems.map { item in
            var copy = item
            copy.isFavorite = favorites.contains(item.id)
            return copy
        }
        if case .loaded = state {
            state = .loaded(items: loadedItems)
        }
    }

    private func loadFirstPage() async {
        loadTask?.cancel()
        loadTask = Task { [weak self] in
            await self?.performInitialFetch()
        }
        await loadTask?.value
    }

    private func performInitialFetch() async {
        state = .loading
        currentPage = 1
        loadedItems = []

        do {
            let query = CharacterQuery(page: 1, name: searchText, status: statusFilter)
            let page = try await fetchCharacters.execute(query: query)
            guard !Task.isCancelled else { return }
            apply(page: page, append: false)
        } catch let error as DomainError {
            guard !Task.isCancelled else { return }
            handle(error: error, isInitialLoad: true)
        } catch {
            guard !Task.isCancelled else { return }
            state = .failed(message: DomainError.unknown.userMessage)
        }
    }

    private func loadNextPageIfNeeded() async {
        guard currentPage < totalPages, !isLoadingNextPage else { return }
        isLoadingNextPage = true
        defer { isLoadingNextPage = false }

        do {
            let nextPage = currentPage + 1
            let query = CharacterQuery(page: nextPage, name: searchText, status: statusFilter)
            let page = try await fetchCharacters.execute(query: query)
            apply(page: page, append: true)
        } catch let error as DomainError where error == .notFound {
            // We've passed the last page – treat as "no more results".
            totalPages = currentPage
        } catch {
            // Pagination failures should not blow away an already-rendered list.
            // We swallow them and let the user pull-to-refresh / scroll again.
        }
    }

    private func applyFilters() async {
        await loadFirstPage()
    }

    // MARK: - Mapping & state transitions

    private func apply(page: CharacterPage, append: Bool) {
        currentPage = page.currentPage
        totalPages = page.totalPages

        if !append { charactersByID.removeAll(keepingCapacity: true) }
        for character in page.characters {
            charactersByID[character.id] = character
        }

        let mapped = page.characters.map { character in
            CharacterListItem(
                id: character.id,
                name: character.name,
                species: character.species,
                status: character.status,
                imageURL: character.imageURL,
                isFavorite: favorites.contains(character.id)
            )
        }

        if append {
            // Defensive de-dup in case the API ever returns overlap.
            let known = Set(loadedItems.map(\.id))
            loadedItems.append(contentsOf: mapped.filter { !known.contains($0.id) })
        } else {
            loadedItems = mapped
        }

        if loadedItems.isEmpty {
            state = .empty(message: emptyMessage())
        } else {
            state = .loaded(items: loadedItems)
        }
    }

    private func handle(error: DomainError, isInitialLoad: Bool) {
        if error == .notFound {
            state = .empty(message: emptyMessage())
            return
        }
        state = .failed(message: error.userMessage)
    }

    private func emptyMessage() -> String {
        if searchText.isEmpty && statusFilter == nil {
            return "No characters yet."
        }
        return "No characters match your filters."
    }
}

// MARK: - View model item

/// The flattened row payload the View consumes. Keeping this separate from
/// the Domain `Character` lets us evolve the row UI without touching the
/// domain (e.g. adding `isFavorite`).
struct CharacterListItem: Identifiable, Hashable {
    let id: Int
    let name: String
    let species: String
    let status: CharacterStatus
    let imageURL: URL?
    var isFavorite: Bool
}
