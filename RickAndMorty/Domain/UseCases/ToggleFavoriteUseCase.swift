//
//  Created by Vaibhav Choudhary on 16/05/26.
//

import Foundation

public nonisolated protocol ToggleFavoriteUseCase: Sendable {
    @discardableResult
    func execute(characterID: Int) async -> Bool
}

public nonisolated struct DefaultToggleFavoriteUseCase: ToggleFavoriteUseCase {
    private let favorites: FavoritesRepository

    public init(favorites: FavoritesRepository) {
        self.favorites = favorites
    }

    @discardableResult
    public func execute(characterID: Int) async -> Bool {
        await favorites.toggle(id: characterID)
    }
}

public nonisolated protocol ObserveFavoritesUseCase: Sendable {
    func current() async -> Set<Int>
    func stream() -> AsyncStream<Set<Int>>
}

public nonisolated struct DefaultObserveFavoritesUseCase: ObserveFavoritesUseCase {
    private let favorites: FavoritesRepository

    public init(favorites: FavoritesRepository) {
        self.favorites = favorites
    }

    public func current() async -> Set<Int> {
        await favorites.favoriteIDs()
    }

    public func stream() -> AsyncStream<Set<Int>> {
        favorites.updates()
    }
}
