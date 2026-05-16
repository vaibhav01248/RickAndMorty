//
//  Created by Vaibhav Choudhary on 16/05/26.
//

import Foundation

/// Life status of a character. Decoupled from any wire / DTO format
/// so the rest of the app never has to reason about unknown raw strings.
public nonisolated enum CharacterStatus: String, Sendable, Hashable, CaseIterable {
    case alive
    case dead
    case unknown

    /// Lenient parser: the API uses `Alive` / `Dead` / `unknown` casing,
    /// and we want a safe default for any unexpected value.
    public init(apiValue: String?) {
        switch apiValue?.lowercased() {
        case "alive": self = .alive
        case "dead":  self = .dead
        default:      self = .unknown
        }
    }

    public var displayName: String {
        switch self {
        case .alive:   return "Alive"
        case .dead:    return "Dead"
        case .unknown: return "Unknown"
        }
    }
}
