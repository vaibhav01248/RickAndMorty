//
//  Created by Vaibhav Choudhary on 16/05/26.
//


import XCTest
@testable import RickAndMorty

final class CharacterMapperTests: XCTestCase {

    func test_map_translatesStatusLeniently() {
        XCTAssertEqual(makeDTO(status: "Alive").mapped.status, .alive)
        XCTAssertEqual(makeDTO(status: "alive").mapped.status, .alive)
        XCTAssertEqual(makeDTO(status: "Dead").mapped.status, .dead)
        XCTAssertEqual(makeDTO(status: "unknown").mapped.status, .unknown)
        XCTAssertEqual(makeDTO(status: "weird-value").mapped.status, .unknown)
    }

    func test_map_parsesEpisodeURLsAndImageURL() {
        let dto = makeDTO(
            image: "https://example.com/img.png",
            episode: ["https://example.com/episode/1", "https://example.com/episode/2"]
        )
        let domain = CharacterMapper.map(dto)
        XCTAssertEqual(domain.imageURL?.absoluteString, "https://example.com/img.png")
        XCTAssertEqual(domain.episodeURLs.map(\.absoluteString),
                       ["https://example.com/episode/1", "https://example.com/episode/2"])
    }

    func test_mapResponse_setsRequestedPageAndTotalPages() throws {
        let data = Data(CharacterPageFixture.charactersJSON.utf8)
        let response = try DefaultNetworkService.makeDecoder()
            .decode(CharactersResponseDTO.self, from: data)

        let page = CharacterMapper.map(response, requestedPage: 7)

        XCTAssertEqual(page.currentPage, 7)
        XCTAssertEqual(page.totalPages, 42)
        XCTAssertEqual(page.characters.count, 2)
        XCTAssertEqual(page.characters.first?.name, "Rick Sanchez")
    }

    // MARK: - Helpers

    private func makeDTO(
        status: String = "Alive",
        image: String = "",
        episode: [String] = []
    ) -> CharacterDTO {
        CharacterDTO(
            id: 1, name: "Rick", status: status, species: "Human",
            type: "", gender: "Male",
            origin: LocationDTO(name: "Earth", url: ""),
            location: LocationDTO(name: "Earth", url: ""),
            image: image, episode: episode,
            url: "", created: ""
        )
    }
}

private extension CharacterDTO {
    var mapped: Character { CharacterMapper.map(self) }
}
