//
//  Created by Vaibhav Choudhary on 16/05/26.
//

import Foundation

nonisolated enum EpisodeMapper {
    static func map(_ dto: EpisodeDTO) -> Episode {
        Episode(id: dto.id, name: dto.name, airDate: dto.airDate, code: dto.episode)
    }
}
