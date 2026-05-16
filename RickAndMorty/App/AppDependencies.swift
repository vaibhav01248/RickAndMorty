//
//  Created by Vaibhav Choudhary on 16/05/26.
//
import Foundation

@MainActor
final class AppDependencies {

    // MARK: - Infrastructure

    let httpClient: HTTPClient
    let network: NetworkService
    let characterRepository: CharacterRepository
    let favoritesRepository: FavoritesRepository
    let characterCache: CharacterCache

    // MARK: - Use Cases

    let fetchCharactersUseCase: FetchCharactersUseCase
    let fetchEpisodesUseCase: FetchEpisodesUseCase
    let toggleFavoriteUseCase: ToggleFavoriteUseCase
    let observeFavoritesUseCase: ObserveFavoritesUseCase

    init(
        baseURL: URL = URL(string: "https://rickandmortyapi.com/api/")!,
        urlSession: URLSession = .shared,
        userDefaults: UserDefaults = .standard
    ) {
        self.httpClient = URLSessionHTTPClient(session: urlSession)
        self.network = DefaultNetworkService(baseURL: baseURL, client: httpClient)
        let cache = FileCharacterCache.makeDefault()
        self.characterCache = cache
        self.characterRepository = DefaultCharacterRepository(network: network, cache: cache)
        self.favoritesRepository = UserDefaultsFavoritesRepository(defaults: userDefaults)

        self.fetchCharactersUseCase = DefaultFetchCharactersUseCase(repository: characterRepository)
        self.fetchEpisodesUseCase = DefaultFetchEpisodesUseCase(repository: characterRepository)
        self.toggleFavoriteUseCase = DefaultToggleFavoriteUseCase(favorites: favoritesRepository)
        self.observeFavoritesUseCase = DefaultObserveFavoritesUseCase(favorites: favoritesRepository)
    }

    // MARK: - Factories

    func makeCharacterListViewModel() -> CharacterListViewModel {
        CharacterListViewModel(
            fetchCharacters: fetchCharactersUseCase,
            toggleFavorite: toggleFavoriteUseCase,
            observeFavorites: observeFavoritesUseCase
        )
    }

    func makeCharacterDetailViewModel(character: Character) -> CharacterDetailViewModel {
        CharacterDetailViewModel(
            character: character,
            fetchEpisodes: fetchEpisodesUseCase,
            toggleFavorite: toggleFavoriteUseCase,
            observeFavorites: observeFavoritesUseCase
        )
    }
}
