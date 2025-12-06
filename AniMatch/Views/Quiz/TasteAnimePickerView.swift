//
//  TasteAnimePickerView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/5/25.
//

import SwiftUI

struct TasteAnimePickerView: View {

    // MARK: - Config
    let minSelection: Int = 3
    let maxSelection: Int = 5

    // MARK: - Search State
    @StateObject private var debouncer = Debouncer()
    @State private var searchResults: [Anime] = []
    @State private var isSearching = false
    @State private var searchError: String? = nil
    @State private var hasSearchedOnce = false

    private var debouncedQuery: String {
        debouncer.debouncedText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: - Rail sources
    private enum RailSource {
        case popularity
        case genre(Int)
        case theme(Int)
    }

    private struct Rail: Identifiable {
        let id = UUID()
        let key: String
        let title: String
        let subtitle: String
        let source: RailSource
    }

    /// Your dynamic rails (based on Jikan genres / themes).
    /// Genre/Theme IDs from Jikan docs.
    private let rails: [Rail] = [
        Rail(
            key: "beginner",
            title: "Beginner Essentials",
            subtitle: "Popular and highly rated.",
            source: .popularity
        ),
        Rail(
            key: "shonen",
            title: "Shonen Powerhouses",
            subtitle: "Action-packed hits.",
            source: .genre(27) // Shounen
        ),
        Rail(
            key: "isekai",
            title: "Isekai & Fantasy",
            subtitle: "Magic & other worlds.",
            source: .genre(10) // Fantasy
        ),
        Rail(
            key: "romance",
            title: "Romance",
            subtitle: "Feels and relationships.",
            source: .genre(22) // Romance
        ),
        Rail(
            key: "comedy",
            title: "Comedy & Chill",
            subtitle: "Lighthearted fun.",
            source: .genre(4) // Comedy
        ),
        Rail(
            key: "dark",
            title: "Dark & Intense",
            subtitle: "Thrillers and darker themes.",
            source: .theme(14) // Horror
        )
    ]

    // Loaded anime per rail key
    @State private var railAnime: [String: [Anime]] = [:]
    @State private var railsLoading = false

    // MARK: - Selection
    @State private var selectedAnime: [Anime] = []

    private var canContinue: Bool {
        selectedAnime.count >= minSelection && selectedAnime.count <= maxSelection
    }

    private func isSelected(_ anime: Anime) -> Bool {
        selectedAnime.contains(where: { $0.id == anime.id })
    }

    private func toggleSelection(_ anime: Anime) {
        if let index = selectedAnime.firstIndex(where: { $0.id == anime.id }) {
            selectedAnime.remove(at: index)
        } else if selectedAnime.count < maxSelection {
            selectedAnime.append(anime)
        }
    }

    // MARK: - Navigation
    @State private var recommendations: [Anime] = []
    @State private var isGenerating = false
    @State private var generationError: String? = nil
    @State private var showResults = false

    // MARK: - Body
    var body: some View {
        ZStack {
            Color.aniBackground.ignoresSafeArea()

            VStack(spacing: 16) {

                headerSection
                searchBar

                Text("Pick \(minSelection)–\(maxSelection) anime you already enjoyed.")
                    .font(.footnote)
                    .foregroundColor(.aniSecondaryText)

                contentSection

                if let error = generationError {
                    Text(error)
                        .font(.footnote)
                        .foregroundColor(.red)
                }

                footerSection
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)

            if isGenerating {
                Color.black.opacity(0.25).ignoresSafeArea()
                ProgressView("Finding anime that match your taste…")
                    .padding()
                    .background(Color.aniCardBackground)
                    .cornerRadius(12)
            }
        }
        .task {
            await loadRailsIfNeeded()
        }
        .onChange(of: debouncer.debouncedText) { _, _ in
            Task { await handleDebouncedQueryChange() }
        }
        .navigationDestination(isPresented: $showResults) {
            TasteQuizResultsView(recommendations: recommendations)
        }
    }

    // MARK: Header
    private var headerSection: some View {
        VStack(alignment: .leading) {
            Text("Pick Anime You Like")
                .font(.title.bold())
                .foregroundColor(.aniPrimaryText)

            Text("We’ll use this to understand your taste.")
                .font(.callout)
                .foregroundColor(.aniSecondaryText)
        }
    }

    // MARK: Search bar
    private var searchBar: some View {
        HStack(spacing: 10) {
            HStack {
                Image(systemName: "magnifyingglass")
                TextField("Search anime…", text: $debouncer.text)
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)
            }
            .padding(10)
            .background(Color.aniCardBackground)
            .cornerRadius(12)

            if !debouncer.text.isEmpty {
                Button { debouncer.text = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.aniSecondaryText)
                }
            }
        }
    }

    // MARK: Content
    @ViewBuilder
    private var contentSection: some View {
        if !debouncedQuery.isEmpty {
            searchResultsSection
        } else {
            curatedRailsSection
        }
    }

    private var curatedRailsSection: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {

                if railsLoading && railAnime.isEmpty {
                    ProgressView("Loading anime…")
                        .padding(.top, 32)
                } else {
                    ForEach(rails) { rail in
                        if let list = railAnime[rail.key], !list.isEmpty {
                            railSection(rail: rail, animes: list)
                        }
                    }
                }
            }
            .padding(.bottom, 12)
        }
    }

    private func railSection(rail: Rail, animes: [Anime]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(rail.title)
                .font(.headline)
                .foregroundColor(.aniPrimaryText)

            Text(rail.subtitle)
                .font(.caption)
                .foregroundColor(.aniSecondaryText)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(animes) { anime in
                        SelectableAnimePoster(
                            anime: anime,
                            isSelected: isSelected(anime)
                        ) { toggleSelection(anime) }
                    }
                }
                .padding(.vertical, 6)
            }
        }
    }

    // MARK: Search results
    @ViewBuilder
    private var searchResultsSection: some View {
        VStack(alignment: .leading) {

            if isSearching {
                ProgressView("Searching…")
                    .padding(.top, 16)
            }

            if let error = searchError {
                Text(error)
                    .foregroundColor(.red)
            }

            ScrollView(showsIndicators: false) {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 16) {
                    ForEach(searchResults) { anime in
                        SelectableAnimePoster(
                            anime: anime,
                            isSelected: isSelected(anime)
                        ) { toggleSelection(anime) }
                    }
                }
                .padding(.vertical, 8)
            }
        }
    }

    // MARK: Footer
    private var footerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("\(selectedAnime.count)/\(maxSelection) selected")
                .font(.footnote)

            Button {
                Task { await generateRecommendationsFromSelected() }
            } label: {
                Text(canContinue ? "See My Matches" : "Pick at least \(minSelection)")
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(canContinue ? Color.aniAccent : Color.aniAccent.opacity(0.4))
                    .foregroundColor(.white)
                    .cornerRadius(14)
            }
            .disabled(!canContinue)
        }
        .padding(.bottom, 12)
    }

    // MARK: Data loading (dynamic genre-based rails!)
    private func loadRailsIfNeeded() async {
        if !railAnime.isEmpty { return }

        await MainActor.run { railsLoading = true }
        var newRailAnime: [String: [Anime]] = [:]

        for rail in rails {
            var list: [Anime] = []

            do {
                let response: JikanAnimeResponse
                switch rail.source {
                case .popularity:
                    response = try await JikanService.shared.fetch(.discoverPopularity())
                case .genre(let gid):
                    response = try await JikanService.shared.fetch(.discoverGenre(genre: gid))
                case .theme(let tid):
                    response = try await JikanService.shared.fetch(.discoverTheme(theme: tid))
                }

                list = response.data.map { Anime.fromJikan($0) }

            } catch {
                print("Failed loading rail:", rail.title, error)
            }

            newRailAnime[rail.key] = list
        }

        await MainActor.run {
            railAnime = newRailAnime
            railsLoading = false
        }
    }

    // MARK: Search + Recommendations
    private func handleDebouncedQueryChange() async {
        if debouncedQuery.isEmpty {
            await MainActor.run {
                searchResults = []
                searchError = nil
                hasSearchedOnce = false
            }
            return
        }
        await performSearch(query: debouncedQuery)
    }

    private func performSearch(query: String) async {
        await MainActor.run {
            isSearching = true
            searchError = nil
            hasSearchedOnce = true
        }

        do {
            let response = try await JikanService.shared.searchAnime(query: query)
            let mapped = response.data.map { Anime.fromJikan($0) }

            await MainActor.run {
                searchResults = mapped
                isSearching = false
            }
        } catch {
            await MainActor.run {
                searchError = "Couldn’t fetch results."
                isSearching = false
            }
        }
    }

    private func generateRecommendationsFromSelected() async {
        guard !selectedAnime.isEmpty else { return }

        await MainActor.run {
            isGenerating = true
            generationError = nil
        }

        var genreSet = Set<String>()
        var themeSet = Set<String>()

        for anime in selectedAnime {
            if let g = anime.genres { genreSet.formUnion(g) }
            if let t = anime.themes { themeSet.formUnion(t) }
        }

        let updatedProfile = TasteProfileStore.shared.applySelections(
            genres: genreSet,
            themes: themeSet,
            demographics: []
        )

        let keywords = updatedProfile.topKeywords(limit: 8)
        let query = keywords.isEmpty ? "anime" : keywords.joined(separator: " ")

        do {
            let response = try await JikanService.shared.searchAnime(query: query)
            var mapped = response.data.map { Anime.fromJikan($0) }

            let selectedIDs = Set(selectedAnime.map { $0.id })
            mapped.removeAll { selectedIDs.contains($0.id) }

            await MainActor.run {
                recommendations = mapped
                isGenerating = false
                showResults = true
            }
        } catch {
            await MainActor.run {
                generationError = "Couldn’t fetch recommendations."
                isGenerating = false
            }
        }
    }
}

// MARK: - Poster view
private struct SelectableAnimePoster: View {
    let anime: Anime
    let isSelected: Bool
    let onTap: () -> Void

    private var posterWidth: CGFloat { UIScreen.main.bounds.width * 0.38 }
    private var posterHeight: CGFloat { UIScreen.main.bounds.width * 0.56 }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading) {
                ZStack(alignment: .topTrailing) {
                    AsyncImage(url: URL(string: anime.imageUrl)) { phase in
                        switch phase {
                        case .success(let img):
                            img.resizable().scaledToFill()
                        case .empty:
                            ProgressView()
                        default:
                            Rectangle().fill(Color.aniCardBackground)
                        }
                    }
                    .frame(width: 140, height: 210)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.aniAccent)
                            .padding(6)
                            .background(Color.black.opacity(0.35))
                            .clipShape(Circle())
                            .offset(x: -4, y: 4)
                    }
                }

                Text(anime.title)
                    .font(.callout.weight(.semibold))
                    .foregroundColor(.aniPrimaryText)
                    .lineLimit(2)
                    .frame(width: posterWidth)
            }
        }
        .buttonStyle(.plain)
    }
}
