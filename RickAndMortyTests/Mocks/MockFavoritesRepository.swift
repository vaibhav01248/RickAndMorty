//
//  MockFavoritesRepository.swift
//  RickAndMortyTests
//

import Foundation
@testable import RickAndMorty

final class MockFavoritesRepository: FavoritesRepository, @unchecked Sendable {

    private let lock = NSLock()
    private var ids: Set<Int>
    private var continuations: [UUID: AsyncStream<Set<Int>>.Continuation] = [:]

    init(initial: Set<Int> = []) {
        self.ids = initial
    }

    func favoriteIDs() async -> Set<Int> {
        lock.lock(); defer { lock.unlock() }
        return ids
    }

    @discardableResult
    func toggle(id: Int) async -> Bool {
        lock.lock()
        let result: Bool
        if ids.contains(id) { ids.remove(id); result = false }
        else { ids.insert(id); result = true }
        let snapshot = ids
        let active = continuations.values
        lock.unlock()

        for c in active { c.yield(snapshot) }
        return result
    }

    func isFavorite(id: Int) async -> Bool {
        lock.lock(); defer { lock.unlock() }
        return ids.contains(id)
    }

    func updates() -> AsyncStream<Set<Int>> {
        AsyncStream { continuation in
            let token = UUID()
            self.lock.lock()
            self.continuations[token] = continuation
            continuation.yield(self.ids)
            self.lock.unlock()
            continuation.onTermination = { [weak self] _ in
                self?.lock.lock()
                self?.continuations.removeValue(forKey: token)
                self?.lock.unlock()
            }
        }
    }
}
