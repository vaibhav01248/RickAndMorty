//
//  Created by Vaibhav Choudhary on 16/05/26.
//


import Foundation
@testable import RickAndMorty

enum CharacterPageFixture {
    static func make(
        ids: ClosedRange<Int> = 1...20,
        currentPage: Int = 1,
        totalPages: Int = 3
    ) -> CharacterPage {
        let chars = ids.map { Character.fixture(id: $0, name: "Character \($0)") }
        return CharacterPage(characters: chars, currentPage: currentPage, totalPages: totalPages)
    }

    static let charactersJSON: String = """
    {
      "info": { "count": 826, "pages": 42, "next": "https://example.com/p2", "prev": null },
      "results": [
        {
          "id": 1,
          "name": "Rick Sanchez",
          "status": "Alive",
          "species": "Human",
          "type": "",
          "gender": "Male",
          "origin": { "name": "Earth (C-137)", "url": "https://example.com/loc/1" },
          "location": { "name": "Citadel of Ricks", "url": "https://example.com/loc/3" },
          "image": "https://example.com/1.jpg",
          "episode": ["https://example.com/episode/1", "https://example.com/episode/2"],
          "url": "https://example.com/character/1",
          "created": "2017-11-04T18:48:46.250Z"
        },
        {
          "id": 2,
          "name": "Morty Smith",
          "status": "Alive",
          "species": "Human",
          "type": "",
          "gender": "Male",
          "origin": { "name": "unknown", "url": "" },
          "location": { "name": "Citadel of Ricks", "url": "https://example.com/loc/3" },
          "image": "https://example.com/2.jpg",
          "episode": ["https://example.com/episode/1"],
          "url": "https://example.com/character/2",
          "created": "2017-11-04T18:50:21.651Z"
        }
      ]
    }
    """
}
