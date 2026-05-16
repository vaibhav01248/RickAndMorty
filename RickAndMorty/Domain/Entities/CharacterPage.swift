//
//  Created by Vaibhav Choudhary on 16/05/26.
//

import Foundation

public nonisolated struct CharacterPage: Sendable, Hashable {
    public let characters: [Character]
    public let currentPage: Int
    public let totalPages: Int

    public init(characters: [Character], currentPage: Int, totalPages: Int) {
        self.characters = characters
        self.currentPage = currentPage
        self.totalPages = totalPages
    }

    public var hasNextPage: Bool { currentPage < totalPages }
    public var nextPage: Int? { hasNextPage ? currentPage + 1 : nil }
}

/// The query a caller sends to the character repository. Bundling these
/// into a single value object keeps the use case / repository signatures
/// stable as we add more filters in future.
public nonisolated struct CharacterQuery: Sendable, Hashable {
    public let page: Int
    public let name: String?
    public let status: CharacterStatus?

    public init(page: Int = 1, name: String? = nil, status: CharacterStatus? = nil) {
        self.page = page
        // Treat blank strings as "no filter" so the rest of the stack
        // does not have to keep checking `isEmpty`.
        let trimmed = name?.trimmingCharacters(in: .whitespacesAndNewlines)
        self.name = (trimmed?.isEmpty ?? true) ? nil : trimmed
        self.status = status
    }
}
