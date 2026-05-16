# RickAndMorty — Rick & Morty iOS App

A small SwiftUI iOS app built on the
[Rick & Morty REST API](https://rickandmortyapi.com/api), demonstrating
Clean Architecture, dependency injection, and async/await.

## Run

Open `RickAndMorty.xcodeproj` in Xcode 15+ and run the **RickAndMorty** scheme on
any iOS Simulator (iOS 16+).

```bash
# Build
xcodebuild -project RickAndMorty.xcodeproj -scheme RickAndMorty \
  -destination 'platform=iOS Simulator,name=iPhone 17' build

# Run unit & snapshot tests
xcodebuild -project RickAndMorty.xcodeproj -scheme RickAndMorty \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -only-testing:RickAndMortyTests test
```

## Architecture at a glance

```
RickAndMorty/
├── App/             ← composition root (no singletons, all DI here)
│   ├── AppDependencies.swift
│   └── RootView.swift
├── Domain/          ← pure Swift, no framework imports
│   ├── Entities/         (Character, Episode, CharacterStatus, …)
│   ├── Repositories/     (protocols only)
│   ├── UseCases/         (FetchCharacters, FetchEpisodes, ToggleFavorite, …)
│   └── Errors/DomainError.swift
├── Data/            ← implements Domain protocols
│   ├── Network/          (HTTPClient protocol, URLSession adapter, NetworkService)
│   ├── DTOs/             (wire format, never crosses layer boundary)
│   ├── Mappers/          (DTO → Domain)
│   ├── Repositories/     (DefaultCharacterRepository, UserDefaultsFavoritesRepository)
│   └── Cache/            (FileCharacterCache for offline fallback)
└── Presentation/    ← SwiftUI Views + ViewModels (the only @MainActor code)
    ├── CharacterList/
    ├── CharacterDetail/
    ├── Common/           (StatusBadge, FilterChips, RemoteImage, Shimmer, ErrorState)
    └── Theme/AppTheme.swift
```

### Layer rules

| Layer | Imports | Owns |
|---|---|---|
| Domain | `Foundation` only | Entities, Use Cases, Repository protocols, errors |
| Data | `Foundation`, networking | Repository implementations, DTOs, mappers, cache |
| Presentation | `SwiftUI`, `Combine` | Views, ViewModels, theme, shared UI |
| App | every layer | Composition root, factories |

The Domain layer never depends on Data or Presentation. ViewModels depend on
Use Case **protocols** (not concrete types), so they're trivial to test.

### Concurrency

The whole project uses `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`. Domain
and Data types are explicitly marked `nonisolated` so their `Sendable` /
`Decodable` conformances aren't bound to the main actor. Only the
Presentation layer is `@MainActor`.

## Features

### Must-haves
- **Paginated character list** — infinite scroll triggered 5 rows from the bottom.
- **Search** — debounced (350 ms) name filter.
- **Detail screen** — all character fields + episodes (name + air date).
- **Status badge** — colour-coded Alive / Dead / Unknown.
- **Clean architecture** — Domain / Data / Presentation, all protocols injected.
- **Mockable network layer** — `HTTPClient` is a protocol; tests use `MockHTTPClient`.
- **Unit tests** — ViewModel, Use Case, NetworkService, Mapper. 19 tests.

### Nice-to-haves included
- ❤️ **Favourites** — heart icon on rows + detail toolbar, persisted via `UserDefaults`,
  changes broadcast across screens through an `AsyncStream`.
- 📡 **Offline fallback** — first unfiltered page is cached on disk; if the network
  fails on the canonical request the cached data is returned.
- 🏷 **Filter chips** — Alive / Dead / Unknown chips, combinable with search.
- ✨ **Shimmer skeletons** — placeholder rows + image placeholders while content loads.
- 🌗 **Dark mode** — uses `Color(.systemBackground)` etc.; status colours adapt via opacity.
- 📸 **Snapshot test** — `CharacterRowSnapshotTests` records baselines on first run; set
  `RECORD_SNAPSHOTS=1` in the test scheme env to re-record.

## Testing strategy

| Test | What it covers |
|---|---|
| `CharacterListViewModelTests` | Initial load, success/failure/empty states, infinite scroll, search debounce, status filter |
| `FetchCharactersUseCaseTests` | Use case forwards the query and propagates errors; query trims blank search text |
| `NetworkServiceTests` | Decode happy path, request construction, mapping of HTTP 404/500/decoding/offline/unknown to `DomainError` |
| `CharacterMapperTests` | DTO → domain mapping, lenient status parsing, URL parsing |
| `CharacterRowSnapshotTests` | Three row states (alive / dead-favourite / unknown) |

Tests use hand-rolled mocks rather than a third-party framework so the
project stays dependency-free.

## What I'd add next given more time

- Persist a favourites *snapshot* of `Character` (name, image) so the
  favourites list works fully offline, not just IDs.
- A "Favourites" tab — the storage already exists, just need the screen.
- Replace the in-house snapshot test with `pointfreeco/swift-snapshot-testing`
  for proper diffing.
- UI tests for the search → result → detail flow.
- Pull-to-refresh on the detail screen for episodes.
