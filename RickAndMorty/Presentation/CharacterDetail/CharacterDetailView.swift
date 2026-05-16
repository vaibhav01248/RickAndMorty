//
//  Created by Vaibhav Choudhary on 16/05/26.
//

import SwiftUI

struct CharacterDetailView: View {
    @StateObject private var viewModel: CharacterDetailViewModel

    init(viewModel: @autoclosure @escaping () -> CharacterDetailViewModel) {
        self._viewModel = StateObject(wrappedValue: viewModel())
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.l) {
                heroHeader
                profileSection
                episodesSection
            }
            .padding(.bottom, AppTheme.Spacing.xl)
        }
        .background(AppTheme.Colors.background.ignoresSafeArea())
        .navigationTitle(viewModel.character.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: viewModel.toggleFavoriteTapped) {
                    Image(systemName: viewModel.isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(viewModel.isFavorite ? Color.pink : AppTheme.Colors.primaryText)
                }
                .accessibilityLabel(viewModel.isFavorite ? "Remove from favourites" : "Add to favourites")
            }
        }
        .task { await viewModel.onAppear() }
    }

    // MARK: - Hero

    private var heroHeader: some View {
        ZStack(alignment: .bottomLeading) {
            RemoteImageView(url: viewModel.character.imageURL, contentMode: .fill)
                .frame(maxWidth: .infinity)
                .frame(height: 320)
                .clipped()

            LinearGradient(
                colors: [Color.black.opacity(0.0), Color.black.opacity(0.6)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 140)
            .frame(maxWidth: .infinity, alignment: .bottom)
            .allowsHitTesting(false)

            VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                Text(viewModel.character.name)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                StatusBadgeView(status: viewModel.character.status)
            }
            .padding(AppTheme.Spacing.l)
        }
    }

    // MARK: - Profile

    private var profileSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.s) {
            sectionTitle("Profile")
            VStack(spacing: 0) {
                profileRow(label: "Status", value: viewModel.character.status.displayName)
                Divider().padding(.leading, AppTheme.Spacing.l)
                profileRow(label: "Species", value: nonEmpty(viewModel.character.species))
                Divider().padding(.leading, AppTheme.Spacing.l)
                profileRow(label: "Gender", value: nonEmpty(viewModel.character.gender))
                if !viewModel.character.type.isEmpty {
                    Divider().padding(.leading, AppTheme.Spacing.l)
                    profileRow(label: "Type", value: viewModel.character.type)
                }
                Divider().padding(.leading, AppTheme.Spacing.l)
                profileRow(label: "Origin", value: nonEmpty(viewModel.character.origin.name))
                Divider().padding(.leading, AppTheme.Spacing.l)
                profileRow(label: "Location", value: nonEmpty(viewModel.character.location.name))
            }
            .background(
                RoundedRectangle(cornerRadius: AppTheme.Radius.l, style: .continuous)
                    .fill(AppTheme.Colors.cardBackground)
            )
        }
        .padding(.horizontal, AppTheme.Spacing.l)
    }

    private func profileRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(AppTheme.Colors.secondaryText)
            Spacer()
            Text(value)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppTheme.Colors.primaryText)
                .multilineTextAlignment(.trailing)
        }
        .padding(.horizontal, AppTheme.Spacing.l)
        .padding(.vertical, AppTheme.Spacing.m)
    }

    // MARK: - Episodes

    private var episodesSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.s) {
            sectionTitle("Episodes")
            episodesContent
        }
        .padding(.horizontal, AppTheme.Spacing.l)
    }

    @ViewBuilder
    private var episodesContent: some View {
        switch viewModel.episodes {
        case .idle, .loading:
            VStack(spacing: 0) {
                ForEach(0..<4, id: \.self) { _ in
                    HStack {
                        VStack(alignment: .leading, spacing: AppTheme.Spacing.s) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(AppTheme.Colors.secondaryBackground)
                                .frame(height: 14)
                                .shimmering()
                            RoundedRectangle(cornerRadius: 4)
                                .fill(AppTheme.Colors.secondaryBackground)
                                .frame(width: 100, height: 12)
                                .shimmering()
                        }
                        Spacer()
                    }
                    .padding(.horizontal, AppTheme.Spacing.l)
                    .padding(.vertical, AppTheme.Spacing.m)
                }
            }
            .background(
                RoundedRectangle(cornerRadius: AppTheme.Radius.l, style: .continuous)
                    .fill(AppTheme.Colors.cardBackground)
            )
        case .loaded(let episodes):
            VStack(spacing: 0) {
                ForEach(Array(episodes.enumerated()), id: \.element.id) { index, episode in
                    EpisodeRowView(episode: episode)
                        .padding(.horizontal, AppTheme.Spacing.l)
                        .padding(.vertical, AppTheme.Spacing.s)
                    if index < episodes.count - 1 {
                        Divider().padding(.leading, AppTheme.Spacing.l)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: AppTheme.Radius.l, style: .continuous)
                    .fill(AppTheme.Colors.cardBackground)
            )
        case .failed(let message):
            ErrorStateView(
                title: "Couldn't load episodes",
                message: message,
                systemImage: "antenna.radiowaves.left.and.right.slash"
            ) {
                Task { await viewModel.loadEpisodes() }
            }
            .frame(height: 200)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.Radius.l, style: .continuous)
                    .fill(AppTheme.Colors.cardBackground)
            )
        }
    }

    // MARK: - Helpers

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.headline)
            .foregroundStyle(AppTheme.Colors.primaryText)
    }

    private func nonEmpty(_ value: String) -> String {
        value.isEmpty ? "Unknown" : value
    }
}
