//
//  Created by Vaibhav Choudhary on 16/05/26.
//

import Foundation

nonisolated struct EpisodeDTO: Decodable, Sendable, Identifiable {
    let id: Int
    let name: String
    let airDate: String
    let episode: String
    let characters: [String]
    let url: String
    let created: String
}
