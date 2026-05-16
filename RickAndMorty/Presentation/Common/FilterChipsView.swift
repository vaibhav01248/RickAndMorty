//
//  Created by Vaibhav Choudhary on 16/05/26.
//

import SwiftUI

struct FilterChipsView: View {
    let selected: CharacterStatus?
    let onSelect: (CharacterStatus?) -> Void

    private static let options: [CharacterStatus?] = [nil] + CharacterStatus.allCases

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppTheme.Spacing.s) {
                ForEach(Self.options, id: \.self) { option in
                    chip(for: option)
                }
            }
            .padding(.horizontal, AppTheme.Spacing.l)
            .padding(.vertical, AppTheme.Spacing.s)
        }
    }

    @ViewBuilder
    private func chip(for option: CharacterStatus?) -> some View {
        let isSelected = option == selected
        let title = option?.displayName ?? "All"
        Button {
            onSelect(option)
        } label: {
            HStack(spacing: AppTheme.Spacing.xs) {
                if let option {
                    Circle().fill(option.color).frame(width: 6, height: 6)
                }
                Text(title).font(.subheadline.weight(.medium))
            }
            .padding(.horizontal, AppTheme.Spacing.m)
            .padding(.vertical, AppTheme.Spacing.s - 1)
            .background(
                Capsule()
                    .fill(isSelected ? AppTheme.Colors.accent.opacity(0.15) : AppTheme.Colors.secondaryBackground)
            )
            .overlay(
                Capsule()
                    .stroke(isSelected ? AppTheme.Colors.accent : AppTheme.Colors.separator,
                            lineWidth: isSelected ? 1 : 0.5)
            )
            .foregroundStyle(isSelected ? AppTheme.Colors.accent : AppTheme.Colors.primaryText)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}
