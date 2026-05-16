//
//  Created by Vaibhav Choudhary on 16/05/26.
//

import Foundation

public nonisolated struct Character: Sendable, Identifiable, Hashable {
    public let id: Int
    public let name: String
    public let status: CharacterStatus
    public let species: String
    public let type: String
    public let gender: String
    public let origin: Location
    public let location: Location
    public let imageURL: URL?
    /// URLs of episodes the character appears in. We keep them as URLs so
    /// the detail Use Case can resolve them through the repository.
    public let episodeURLs: [URL]

    public init(
        id: Int,
        name: String,
        status: CharacterStatus,
        species: String,
        type: String,
        gender: String,
        origin: Location,
        location: Location,
        imageURL: URL?,
        episodeURLs: [URL]
    ) {
        self.id = id
        self.name = name
        self.status = status
        self.species = species
        self.type = type
        self.gender = gender
        self.origin = origin
        self.location = location
        self.imageURL = imageURL
        self.episodeURLs = episodeURLs
    }
}

public nonisolated struct Location: Sendable, Hashable {
    public let name: String
    public let url: URL?

    public init(name: String, url: URL?) {
        self.name = name
        self.url = url
    }
}
