//
//  Created by Vaibhav Choudhary on 16/05/26.
//
import SwiftUI

struct StatusBadgeView: View {
    let status: CharacterStatus

    var body: some View {
        HStack(spacing: AppTheme.Spacing.xs) {
            Circle()
                .fill(status.color)
                .frame(width: 8, height: 8)
            Text(status.displayName)
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.Colors.primaryText)
        }
        .padding(.horizontal, AppTheme.Spacing.s)
        .padding(.vertical, AppTheme.Spacing.xxs + 2)
        .background(
            Capsule().fill(status.color.opacity(0.15))
        )
        .overlay(
            Capsule().stroke(status.color.opacity(0.35), lineWidth: 0.5)
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Status: \(status.displayName)")
    }
}
