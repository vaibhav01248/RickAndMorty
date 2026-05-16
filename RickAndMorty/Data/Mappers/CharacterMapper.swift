//
//  Created by Vaibhav Choudhary on 16/05/26.
//

import Foundation

nonisolated enum CharacterMapper {
    static func map(_ dto: CharacterDTO) -> Character {
        Character(
            id: dto.id,
            name: dto.name,
            status: CharacterStatus(apiValue: dto.status),
            species: dto.species,
            type: dto.type,
            gender: dto.gender,
            origin: map(dto.origin),
            location: map(dto.location),
            imageURL: URL(string: dto.image),
            episodeURLs: dto.episode.compactMap(URL.init(string:))
        )
    }

    static func map(_ dto: LocationDTO) -> Location {
        Location(name: dto.name, url: URL(string: dto.url))
    }

    static func map(_ response: CharactersResponseDTO, requestedPage: Int) -> CharacterPage {
        CharacterPage(
            characters: response.results.map(map(_:)),
            currentPage: requestedPage,
            totalPages: response.info.pages
        )
    }
}
