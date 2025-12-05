//
//  SearchView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/4/25.
//

import SwiftUI

struct SearchView: View {
    @EnvironmentObject var watchlistModel: WatchlistModel
    @StateObject private var debouncer = Debouncer()

    // Library + search state
    @State private var allAnime: [Anime] = []          // always shown as library
    @State private var searchResults: [Anime] = []     // remote Jikan results
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    @State private var hasSearchedOnce: Bool = false

    @State private var selectedAnime: Anime? = nil

    // Sort & filter
    enum SortOption: String, CaseIterable, Identifiable {
        case bestMatch = "Best Match"
        case titleAZ   = "Title A–Z"
        case scoreHigh = "Score ↓"
        case scoreLow  = "Score ↑"
        case popular   = "Popularity"

        var id: String { rawValue }
    }

    enum StatusFilter: String, CaseIterable, Identifiable {
        case all        = "All"
        case watchlist  = "Watchlist"
        case completed  = "Completed"

        var id: String { rawValue }
    }

    @State private var sortOption: SortOption = .bestMatch
    @State private var statusFilter: StatusFilter = .all

    // MARK: - Derived list shown in UI
    private var displayedAnime: [Anime] {
        // If user has searched, show search results.
        // If not, show local library.
        let base: [Anime] = hasSearchedOnce && !debouncedQuery.isEmpty
            ? searchResults
            : allAnime

        // Filter by status (All / Watchlist / Completed)
        let filtered: [Anime] = base.filter { anime in
            switch statusFilter {
            case .all:
                return true
            case .watchlist:
                return watchlistModel.watchlist.contains(where: { $0.id == anime.id })
            case .completed:
                return watchlistModel.completed.contains(where: { $0.id == anime.id })
            }
        }

        // Apply sort
        return sorted(filtered, by: sortOption)
    }

    // Convenience
    private var debouncedQuery: String {
        debouncer.debouncedText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.aniBackground.ignoresSafeArea()

                VStack(spacing: 16) {

                    // SEARCH BAR
                    searchBar

                    // FILTERS
                    filterRow

                    // CONTENT
                    if isLoading && displayedAnime.isEmpty {
                        Spacer()
                        ProgressView("Searching anime…")
                            .foregroundColor(Color.aniPrimaryText)
                        Spacer()
                    } else {
                        ScrollView(showsIndicators: false) {
                            LazyVStack(spacing: 14) {
                                if displayedAnime.isEmpty {
                                    emptyState
                                } else {
                                    ForEach(displayedAnime) { anime in
                                        SearchResultRow(anime: anime)
                                            .onTapGesture {
                                                selectedAnime = anime
                                            }
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.top, 4)
                        }
                    }

                    if let error = errorMessage {
                        Text(error)
                            .font(.footnote)
                            .foregroundColor(.red)
                            .padding(.horizontal, 16)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.top, 12)
            }
            .navigationTitle("Search")
            .navigationBarTitleDisplayMode(.large)
            .navigationDestination(item: $selectedAnime) { anime in
                AnimeDetailView(
                    anime: anime,
                    origin: .home,
                    currentStep: .constant(0)
                )
            }
            .task {
                await loadLibraryIfNeeded()
            }
            // ✅ iOS 17-style onChange: zero-parameter closure
            .onChange(of: debouncer.debouncedText) {
                let newValue = debouncer.debouncedText
                Task {
                    await handleDebouncedQueryChange(newValue)
                }
            }
        }
    }
}

// MARK: - UI Pieces

extension SearchView {

    private var searchBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(Color.aniSecondaryText)

                TextField("Search anime…", text: $debouncer.text)
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)
            }
            .padding(10)
            .background(Color.aniCardBackground)
            .cornerRadius(12)

            if !debouncer.text.isEmpty {
                Button {
                    debouncer.text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(Color.aniSecondaryText)
                        .font(.title3)
                }
            }
        }
        .padding(.horizontal, 16)
    }

    private var filterRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                // Sort
                Menu {
                    ForEach(SortOption.allCases) { option in
                        Button(option.rawValue) {
                            sortOption = option
                        }
                    }
                } label: {
                    Label("Sort: \(sortOption.rawValue)", systemImage: "arrow.up.arrow.down")
                        .font(.caption)
                }

                Spacer()

                // Filter
                Menu {
                    ForEach(StatusFilter.allCases) { filter in
                        Button(filter.rawValue) {
                            statusFilter = filter
                        }
                    }
                } label: {
                    Label("Filter: \(statusFilter.rawValue)", systemImage: "line.3.horizontal.decrease.circle")
                        .font(.caption)
                }
            }
            .foregroundColor(Color.aniSecondaryText)
            .padding(.horizontal, 16)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Text(hasSearchedOnce ? "No results" : "Browse the library")
                .font(.headline)
                .foregroundColor(Color.aniPrimaryText)

            Text(
                hasSearchedOnce
                ? "Try a different title or tweak your filters."
                : "Start typing above, or scroll through popular anime below."
            )
            .font(.caption)
            .foregroundColor(Color.aniSecondaryText)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 24)
        }
        .padding(.top, 40)
    }
}

// MARK: - Data / Search Logic

extension SearchView {

    /// Initial library: top anime from Jikan, used as "All Anime" under search bar.
    private func loadLibraryIfNeeded() async {
        if !allAnime.isEmpty { return }

        isLoading = true
        defer { isLoading = false }

        do {
            let response: JikanAnimeResponse = try await JikanService.shared.fetch(.topAnime)
            allAnime = response.data.map { Anime.fromJikan($0) }
        } catch {
            print("Library load error:", error)
            // Don't block search if this fails; just leave library empty.
        }
    }

    private func handleDebouncedQueryChange(_ newValue: String) async {
        let trimmed = newValue.trimmingCharacters(in: .whitespacesAndNewlines)

        // If query is empty → show library, don't search, no error.
        if trimmed.isEmpty {
            await MainActor.run {
                hasSearchedOnce = false
                searchResults = []
                errorMessage = nil
                isLoading = false
            }
            return
        }

        await performSearch(query: trimmed)
    }

    private func performSearch(query: String) async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
            hasSearchedOnce = true
        }

        do {
            // Jikan search
            let response = try await JikanService.shared.searchAnime(query: query)
            let mapped = response.data.map { Anime.fromJikan($0) }

            await MainActor.run {
                self.searchResults = mapped
                self.isLoading = false
            }

        } catch {
            // Ignore cancellations (they happen when user types fast)
            if let urlError = error as? URLError, urlError.code == .cancelled {
                await MainActor.run {
                    self.isLoading = false
                }
                return
            }

            print("Search error:", error)
            await MainActor.run {
                self.errorMessage = "Couldn’t fetch search results. Try again."
                self.isLoading = false
            }
        }
    }

    // Simple sorting helpers, no SortComparator needed
    private func sorted(_ list: [Anime], by option: SortOption) -> [Anime] {
        switch option {
        case .bestMatch:
            // Keep original order (Jikan relevance or library order)
            return list

        case .titleAZ:
            return list.sorted { $0.title < $1.title }

        case .scoreHigh:
            return list.sorted {
                ($0.malScore ?? 0) > ($1.malScore ?? 0)
            }

        case .scoreLow:
            return list.sorted {
                ($0.malScore ?? 0) < ($1.malScore ?? 0)
            }

        case .popular:
            // Lower popularityRank = more popular
            return list.sorted {
                ($0.popularityRank ?? Int.max) < ($1.popularityRank ?? Int.max)
            }
        }
    }
}

// MARK: - Row View for Library/Search Results

struct SearchResultRow: View {
    let anime: Anime

    var body: some View {
        HStack(spacing: 12) {
            // Thumbnail
            thumbnail
                .frame(width: 70, height: 100)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .shadow(color: .black.opacity(0.15), radius: 6, x: 0, y: 3)

            VStack(alignment: .leading, spacing: 6) {
                Text(anime.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color.aniPrimaryText)
                    .lineLimit(2)

                if let genres = anime.genres, !genres.isEmpty {
                    Text(genres.prefix(3).joined(separator: " • "))
                        .font(.caption)
                        .foregroundColor(Color.aniSecondaryText)
                        .lineLimit(1)
                }

                if let score = anime.malScore {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.caption2)
                        Text(String(format: "%.2f", score))
                    }
                    .font(.caption)
                    .foregroundColor(.yellow.opacity(0.9))
                }
            }

            Spacer()
        }
    }

    @ViewBuilder
    private var thumbnail: some View {
        if anime.imageUrl.hasPrefix("http"),
           let url = URL(string: anime.imageUrl) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let img):
                    img.resizable().scaledToFill()
                case .empty:
                    ZStack {
                        Color.aniCardBackground
                        ProgressView()
                    }
                case .failure(_):
                    placeholder
                @unknown default:
                    placeholder
                }
            }
        } else if let uiImage = UIImage(named: anime.imageUrl) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
        } else {
            placeholder
        }
    }

    private var placeholder: some View {
        ZStack {
            Color.aniCardBackground
            Text("No Image")
                .font(.caption2)
                .foregroundColor(Color.aniSecondaryText)
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        SearchView()
            .environmentObject(WatchlistModel())
    }
}
