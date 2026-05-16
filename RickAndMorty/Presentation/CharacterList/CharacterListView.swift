//
//  Created by Vaibhav Choudhary on 16/05/26.
//
import SwiftUI

struct CharacterListView: View {
    @StateObject private var viewModel: CharacterListViewModel
    private let detailFactory: (Character) -> CharacterDetailView

    init(
        viewModel: @autoclosure @escaping () -> CharacterListViewModel,
        detailFactory: @escaping (Character) -> CharacterDetailView
    ) {
        self._viewModel = StateObject(wrappedValue: viewModel())
        self.detailFactory = detailFactory
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                FilterChipsView(
                    selected: viewModel.statusFilter,
                    onSelect: viewModel.onStatusFilterChange(_:)
                )
                .background(AppTheme.Colors.background)
                Divider().opacity(0.4)
                contentView
            }
            .background(AppTheme.Colors.background.ignoresSafeArea())
            .navigationTitle("Characters")
            .navigationBarTitleDisplayMode(.large)
            .searchable(
                text: Binding(
                    get: { viewModel.searchText },
                    set: { viewModel.onSearchTextChange($0) }
                ),
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Search by name"
            )
            .task { await viewModel.onAppear() }
        }
    }

    @ViewBuilder
    private var contentView: some View {
        switch viewModel.state {
        case .idle, .loading:
            skeletonList
        case .loaded(let items):
            loadedList(items: items)
        case .empty(let message):
            EmptyStateView(title: "No results", message: message)
        case .failed(let message):
            ErrorStateView(message: message) {
                Task { await viewModel.retry() }
            }
        }
    }

    private var skeletonList: some View {
        List(0..<8, id: \.self) { _ in
            CharacterRowSkeleton()
                .listRowBackground(AppTheme.Colors.background)
        }
        .listStyle(.plain)
        .scrollDisabled(true)
    }

    private func loadedList(items: [CharacterListItem]) -> some View {
        List {
            ForEach(items) { item in
                rowLink(for: item)
                    .listRowBackground(AppTheme.Colors.background)
                    .task { await viewModel.onItemAppear(item) }
            }
            if viewModel.isLoadingNextPage {
                HStack { Spacer(); ProgressView(); Spacer() }
                    .padding(.vertical, AppTheme.Spacing.s)
                    .listRowBackground(AppTheme.Colors.background)
            }
        }
        .listStyle(.plain)
        .refreshable { await viewModel.retry() }
    }

    @ViewBuilder
    private func rowLink(for item: CharacterListItem) -> some View {
        if let character = viewModel.charactersByID[item.id] {
            NavigationLink {
                detailFactory(character)
            } label: {
                CharacterRowView(item: item) {
                    viewModel.toggleFavorite(for: item.id)
                }
            }
        } else {
            // Defensive: should not happen because items are derived from
            // `charactersByID`, but render a non-tappable row instead of
            // crashing if it ever does.
            CharacterRowView(item: item) {
                viewModel.toggleFavorite(for: item.id)
            }
        }
    }
}
