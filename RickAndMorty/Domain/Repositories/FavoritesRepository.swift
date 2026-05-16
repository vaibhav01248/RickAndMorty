//
//  Created by Vaibhav Choudhary on 16/05/26.
//

import Foundation

public nonisolated protocol FavoritesRepository: Sendable {
    /// Snapshot of favourite character IDs.
    func favoriteIDs() async -> Set<Int>
    /// Toggle a favourite. Returns the resulting "isFavorite" state.
    @discardableResult
    func toggle(id: Int) async -> Bool
    func isFavorite(id: Int) async -> Bool
    /// An async stream of favourite-id sets that emits whenever favourites
    /// change. Lets the UI react across screens without a singleton.
    func updates() -> AsyncStream<Set<Int>>
}
