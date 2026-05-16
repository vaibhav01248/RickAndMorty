//
//  Created by Vaibhav Choudhary on 16/05/26.
//

import SwiftUI

enum AppTheme {
    enum Colors {
        static let background = Color(.systemBackground)
        static let secondaryBackground = Color(.secondarySystemBackground)
        static let groupedBackground = Color(.systemGroupedBackground)
        static let cardBackground = Color(.secondarySystemBackground)

        static let primaryText = Color(.label)
        static let secondaryText = Color(.secondaryLabel)
        static let tertiaryText = Color(.tertiaryLabel)

        static let separator = Color(.separator)
        static let accent = Color.accentColor

        // Status colours. We fix these explicitly (rather than using systemX)
        // because the meaning of "alive / dead" is the same in light and
        // dark mode. They still adapt their luminance via the .opacity
        // backgrounds below so they look right in both modes.
        static let statusAlive = Color(red: 0.32, green: 0.78, blue: 0.42)
        static let statusDead = Color(red: 0.92, green: 0.31, blue: 0.31)
        static let statusUnknown = Color(.systemGray)
    }

    enum Spacing {
        static let xxs: CGFloat = 2
        static let xs: CGFloat = 4
        static let s: CGFloat = 8
        static let m: CGFloat = 12
        static let l: CGFloat = 16
        static let xl: CGFloat = 24
    }

    enum Radius {
        static let s: CGFloat = 8
        static let m: CGFloat = 12
        static let l: CGFloat = 16
    }
}

extension CharacterStatus {
    var color: Color {
        switch self {
        case .alive:   return AppTheme.Colors.statusAlive
        case .dead:    return AppTheme.Colors.statusDead
        case .unknown: return AppTheme.Colors.statusUnknown
        }
    }
}
