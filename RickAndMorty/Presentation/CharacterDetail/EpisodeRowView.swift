//
//  EpisodeRowView.swift
//  RickAndMorty
//

import SwiftUI

struct EpisodeRowView: View {
    let episode: Episode

    var body: some View {
        HStack(alignment: .center, spacing: AppTheme.Spacing.m) {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.xxs) {
                Text(episode.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.Colors.primaryText)
                    .lineLimit(2)
                Text(episode.airDate)
                    .font(.caption)
                    .foregroundStyle(AppTheme.Colors.secondaryText)
            }
            Spacer(minLength: 0)
            Text(episode.code)
                .font(.caption.monospaced())
                .padding(.horizontal, AppTheme.Spacing.s)
                .padding(.vertical, AppTheme.Spacing.xxs + 2)
                .background(
                    Capsule().fill(AppTheme.Colors.secondaryBackground)
                )
                .foregroundStyle(AppTheme.Colors.secondaryText)
        }
        .padding(.vertical, AppTheme.Spacing.xxs)
    }
}
