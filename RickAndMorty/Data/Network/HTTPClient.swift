//
//  Created by Vaibhav Choudhary on 16/05/26.
//

import Foundation

public nonisolated protocol HTTPClient: Sendable {
    /// Performs the request. Implementations should NOT throw on non-2xx
    /// responses; that mapping is the responsibility of NetworkService so
    /// the protocol can be reused for non-REST scenarios.
    func data(for request: URLRequest) async throws -> (Data, HTTPURLResponse)
}
