//
//  Created by Vaibhav Choudhary on 16/05/26.
//
import Foundation

nonisolated protocol CharacterCache: Sendable {
    func save(_ page: CharacterPage) async
    func load() async -> CharacterPage?
}

nonisolated actor FileCharacterCache: CharacterCache {
    private let fileURL: URL
    private let fileManager: FileManager

    init(fileURL: URL, fileManager: FileManager = .default) {
        self.fileURL = fileURL
        self.fileManager = fileManager
    }

    /// Convenience initializer that drops the cache file in the
    /// app's Caches directory. If the directory is unavailable for some
    /// reason we fall back to the temp dir.
    static func makeDefault() -> FileCharacterCache {
        let manager = FileManager.default
        let caches = (try? manager.url(for: .cachesDirectory, in: .userDomainMask, appropriateFor: nil, create: true))
            ?? URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
        let url = caches.appendingPathComponent("character_first_page.json")
        return FileCharacterCache(fileURL: url)
    }

    func save(_ page: CharacterPage) async {
        let snapshot = CachedPage(page: page)
        do {
            let data = try JSONEncoder().encode(snapshot)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            // Cache failures should never crash the app – we just log.
            #if DEBUG
            print("CharacterCache save failed: \(error)")
            #endif
        }
    }

    func load() async -> CharacterPage? {
        guard fileManager.fileExists(atPath: fileURL.path),
              let data = try? Data(contentsOf: fileURL),
              let snapshot = try? JSONDecoder().decode(CachedPage.self, from: data) else {
            return nil
        }
        return snapshot.page
    }
}

// MARK: - Codable snapshot

/// We mirror the domain entities into a Codable shape rather than making the
/// domain conform to Codable, so the domain stays framework-free.
private nonisolated struct CachedPage: Codable {
    let characters: [CachedCharacter]
    let currentPage: Int
    let totalPages: Int

    init(page: CharacterPage) {
        self.characters = page.characters.map(CachedCharacter.init)
        self.currentPage = page.currentPage
        self.totalPages = page.totalPages
    }

    var page: CharacterPage {
        CharacterPage(
            characters: characters.map { $0.character },
            currentPage: currentPage,
            totalPages: totalPages
        )
    }
}

private nonisolated struct CachedCharacter: Codable {
    let id: Int
    let name: String
    let status: String
    let species: String
    let type: String
    let gender: String
    let originName: String
    let originURL: String?
    let locationName: String
    let locationURL: String?
    let imageURL: String?
    let episodeURLs: [String]

    init(_ c: Character) {
        id = c.id
        name = c.name
        status = c.status.rawValue
        species = c.species
        type = c.type
        gender = c.gender
        originName = c.origin.name
        originURL = c.origin.url?.absoluteString
        locationName = c.location.name
        locationURL = c.location.url?.absoluteString
        imageURL = c.imageURL?.absoluteString
        episodeURLs = c.episodeURLs.map(\.absoluteString)
    }

    var character: Character {
        Character(
            id: id,
            name: name,
            status: CharacterStatus(rawValue: status) ?? .unknown,
            species: species,
            type: type,
            gender: gender,
            origin: Location(name: originName, url: originURL.flatMap(URL.init(string:))),
            location: Location(name: locationName, url: locationURL.flatMap(URL.init(string:))),
            imageURL: imageURL.flatMap(URL.init(string:)),
            episodeURLs: episodeURLs.compactMap(URL.init(string:))
        )
    }
}
