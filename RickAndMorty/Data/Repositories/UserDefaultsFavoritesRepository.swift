//
//  Created by Vaibhav Choudhary on 16/05/26.
//

import Foundation

public nonisolated final class UserDefaultsFavoritesRepository: FavoritesRepository, @unchecked Sendable {
    // UserDefaults is documented as thread-safe, so we mark this class
    // @unchecked Sendable rather than wrapping every access in a queue.
    private let defaults: UserDefaults
    private let key: String
    private let state: FavoritesState

    public init(defaults: UserDefaults = .standard, key: String = "favorite_character_ids") {
        self.defaults = defaults
        self.key = key
        let initial = Set((defaults.array(forKey: key) as? [Int]) ?? [])
        self.state = FavoritesState(initial: initial)
    }

    public func favoriteIDs() async -> Set<Int> {
        await state.current
    }

    @discardableResult
    public func toggle(id: Int) async -> Bool {
        let result = await state.toggle(id: id)
        persist(await state.current)
        return result
    }

    public func isFavorite(id: Int) async -> Bool {
        await state.current.contains(id)
    }

    public func updates() -> AsyncStream<Set<Int>> {
        // Bridge state actor's stream to the protocol's return type.
        AsyncStream { continuation in
            let task = Task {
                for await value in await state.subscribe() {
                    continuation.yield(value)
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    // MARK: - Private

    private func persist(_ ids: Set<Int>) {
        defaults.set(Array(ids), forKey: key)
    }
}

/// Actor protecting concurrent reads/writes and broadcasting updates.
/// Kept private so the protocol surface stays clean.
private nonisolated actor FavoritesState {
    private(set) var current: Set<Int>
    private var continuations: [UUID: AsyncStream<Set<Int>>.Continuation] = [:]

    init(initial: Set<Int>) {
        self.current = initial
    }

    @discardableResult
    func toggle(id: Int) -> Bool {
        let result: Bool
        if current.contains(id) {
            current.remove(id)
            result = false
        } else {
            current.insert(id)
            result = true
        }
        broadcast()
        return result
    }

    func subscribe() -> AsyncStream<Set<Int>> {
        AsyncStream { continuation in
            let token = UUID()
            continuations[token] = continuation
            continuation.yield(current)
            continuation.onTermination = { [weak self] _ in
                Task { await self?.unsubscribe(token: token) }
            }
        }
    }

    private func unsubscribe(token: UUID) {
        continuations.removeValue(forKey: token)
    }

    private func broadcast() {
        let snapshot = current
        for continuation in continuations.values {
            continuation.yield(snapshot)
        }
    }
}
