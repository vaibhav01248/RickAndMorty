//
//  Created by Vaibhav Choudhary on 16/05/26.
//
import SwiftUI

struct CharacterRowView: View {
    let item: CharacterListItem
    let onFavoriteTap: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: AppTheme.Spacing.m) {
            RemoteImageView(url: item.imageURL)
                .frame(width: 64, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.m, style: .continuous))

            VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                Text(item.name)
                    .font(.headline)
                    .foregroundStyle(AppTheme.Colors.primaryText)
                    .lineLimit(1)
                Text(item.species.isEmpty ? "Unknown species" : item.species)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.Colors.secondaryText)
                    .lineLimit(1)
                StatusBadgeView(status: item.status)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button(action: onFavoriteTap) {
                Image(systemName: item.isFavorite ? "heart.fill" : "heart")
                    .font(.title3)
                    .foregroundStyle(item.isFavorite ? Color.pink : AppTheme.Colors.secondaryText)
                    .frame(width: 36, height: 36)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(item.isFavorite ? "Remove from favourites" : "Add to favourites")
        }
        .padding(.vertical, AppTheme.Spacing.xs)
        .contentShape(Rectangle())
        .accessibilityElement(children: .contain)
    }
}

/// Skeleton row used while the first page is loading. Mirrors the layout
/// of CharacterRowView so the transition feels seamless.
struct CharacterRowSkeleton: View {
    var body: some View {
        HStack(alignment: .center, spacing: AppTheme.Spacing.m) {
            RoundedRectangle(cornerRadius: AppTheme.Radius.m, style: .continuous)
                .fill(AppTheme.Colors.secondaryBackground)
                .frame(width: 64, height: 64)
                .shimmering()

            VStack(alignment: .leading, spacing: AppTheme.Spacing.s) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(AppTheme.Colors.secondaryBackground)
                    .frame(height: 14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .shimmering()
                RoundedRectangle(cornerRadius: 4)
                    .fill(AppTheme.Colors.secondaryBackground)
                    .frame(width: 120, height: 12)
                    .shimmering()
                RoundedRectangle(cornerRadius: 8)
                    .fill(AppTheme.Colors.secondaryBackground)
                    .frame(width: 70, height: 18)
                    .shimmering()
            }
        }
        .padding(.vertical, AppTheme.Spacing.xs)
        .accessibilityHidden(true)
    }
}
