//
//  Created by Vaibhav Choudhary on 16/05/26.
//

import Foundation
import Combine

@MainActor
final class CharacterDetailViewModel: ObservableObject {

    enum EpisodesState: Equatable {
        case idle
        case loading
        case loaded([Episode])
        case failed(message: String)
    }

    let character: Character

    @Published private(set) var episodes: EpisodesState = .idle
    @Published private(set) var isFavorite: Bool = false

    private let fetchEpisodes: FetchEpisodesUseCase
    private let toggleFavorite: ToggleFavoriteUseCase
    private let observeFavorites: ObserveFavoritesUseCase
    private var loadTask: Task<Void, Never>?
    private var favoritesTask: Task<Void, Never>?

    init(
        character: Character,
        fetchEpisodes: FetchEpisodesUseCase,
        toggleFavorite: ToggleFavoriteUseCase,
        observeFavorites: ObserveFavoritesUseCase
    ) {
        self.character = character
        self.fetchEpisodes = fetchEpisodes
        self.toggleFavorite = toggleFavorite
        self.observeFavorites = observeFavorites
    }

    deinit {
        loadTask?.cancel()
        favoritesTask?.cancel()
    }

    func onAppear() async {
        startObservingFavorites()
        if case .idle = episodes {
            await loadEpisodes()
        }
    }

    func loadEpisodes() async {
        loadTask?.cancel()
        let task = Task { [weak self] in
            await self?.performEpisodesLoad()
            return ()
        }
        loadTask = task
        await task.value
    }

    func toggleFavoriteTapped() {
        Task { await toggleFavorite.execute(characterID: character.id) }
    }

    private func performEpisodesLoad() async {
        episodes = .loading
        do {
            let result = try await fetchEpisodes.execute(urls: character.episodeURLs)
            guard !Task.isCancelled else { return }
            episodes = .loaded(result)
        } catch let error as DomainError {
            guard !Task.isCancelled else { return }
            episodes = .failed(message: error.userMessage)
        } catch {
            guard !Task.isCancelled else { return }
            episodes = .failed(message: DomainError.unknown.userMessage)
        }
    }

    private func startObservingFavorites() {
        favoritesTask?.cancel()
        favoritesTask = Task { [weak self] in
            guard let self else { return }
            for await ids in self.observeFavorites.stream() {
                guard !Task.isCancelled else { return }
                self.isFavorite = ids.contains(self.character.id)
            }
        }
    }
}
