//
//  Created by Vaibhav Choudhary on 16/05/26.
//

import Foundation

public nonisolated struct Episode: Sendable, Identifiable, Hashable {
    public let id: Int
    public let name: String
    public let airDate: String
    public let code: String

    public init(id: Int, name: String, airDate: String, code: String) {
        self.id = id
        self.name = name
        self.airDate = airDate
        self.code = code
    }
}
