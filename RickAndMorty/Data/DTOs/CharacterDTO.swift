//
//  Created by Vaibhav Choudhary on 16/05/26.
//

import Foundation

nonisolated struct CharactersResponseDTO: Decodable, Sendable {
    let info: PageInfoDTO
    let results: [CharacterDTO]
}

nonisolated struct PageInfoDTO: Decodable, Sendable {
    let count: Int
    let pages: Int
    let next: String?
    let prev: String?
}

nonisolated struct CharacterDTO: Decodable, Sendable, Identifiable {
    let id: Int
    let name: String
    let status: String
    let species: String
    let type: String
    let gender: String
    let origin: LocationDTO
    let location: LocationDTO
    let image: String
    let episode: [String]
    let url: String
    let created: String
}

nonisolated struct LocationDTO: Decodable, Sendable {
    let name: String
    let url: String
}
