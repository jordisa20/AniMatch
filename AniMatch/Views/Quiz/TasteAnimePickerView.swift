//
//  TasteAnimePickerView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/5/25.
//

import SwiftUI
import Foundation

struct TasteAnimePickerView: View {

    // MARK: - Config
    let minSelection: Int = 3
    let maxSelection: Int = 5

    // MARK: - Search
    @StateObject private var debouncer = Debouncer()
    @State private var searchResults: [Anime] = []
    @State private var isSearching = false
    @State private var searchError: String? = nil
    @State private var hasSearchedOnce = false

    private var debouncedQuery: String {
        debouncer.debouncedText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: Popular
    @State private var popularAnime: [Anime] = []
    @State private var loadingPopular = false

    // MARK: Selection
    @State private var selectedAnime: [Anime] = []

    private var canContinue: Bool {
        selectedAnime.count >= minSelection && selectedAnime.count <= maxSelection
    }

    private func isSelected(_ anime: Anime) -> Bool {
        selectedAnime.contains(where: { $0.id == anime.id })
    }

    private func toggleSelection(_ anime: Anime) {
        if let i = selectedAnime.firstIndex(where: { $0.id == anime.id }) {
            selectedAnime.remove(at: i)
        } else if selectedAnime.count < maxSelection {
            selectedAnime.append(anime)
        }
    }

    // MARK: Recommendations
    @State private var recommendations: [Anime] = []
    @State private var isGenerating = false
    @State private var generationError: String? = nil
    @State private var showResults = false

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

                if let e = generationError {
                    Text(e)
                        .foregroundColor(.red)
                }

                footerSection
            }
            .padding(.horizontal,20)
            .padding(.top,12)

            if isGenerating {
                Color.black.opacity(0.25).ignoresSafeArea()
                ProgressView("Finding anime that match your taste…")
                    .padding()
                    .background(Color.aniCardBackground)
                    .cornerRadius(12)
            }
        }
        .task {
            await loadPopular()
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
        HStack {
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
            popularSection
        }
    }

    // MARK: Popular section (2-column grid!)
    private var popularSection: some View {
        ScrollView(showsIndicators:false) {
            if loadingPopular {
                ProgressView("Loading…")
                    .padding(.top,32)
            }

            LazyVGrid(columns:[
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing:16) {

                ForEach(popularAnime) { anime in
                    SelectableAnimePoster(
                        anime: anime,
                        isSelected: isSelected(anime),
                        onTap: { toggleSelection(anime) }
                    )
                }
            }
            .padding(.vertical,8)
        }
    }

    // MARK: Search results
    @ViewBuilder
    private var searchResultsSection: some View {
        ScrollView(showsIndicators:false){
            if isSearching {
                ProgressView("Searching…")
                    .padding(.top,16)
            }
            LazyVGrid(columns:[
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing:16) {

                ForEach(searchResults) { anime in
                    SelectableAnimePoster(
                        anime: anime,
                        isSelected: isSelected(anime),
                        onTap: { toggleSelection(anime) }
                    )
                }
            }
            .padding(.vertical,8)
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
                    .frame(maxWidth:.infinity, minHeight:50)
                    .background(canContinue ? Color.aniAccent : Color.aniAccent.opacity(0.3))
                    .foregroundColor(.white)
                    .cornerRadius(14)
            }
            .disabled(!canContinue)
        }
        .padding(.bottom,12)
    }

    // MARK: Load Popular
    private func loadPopular() async {
        await MainActor.run { loadingPopular = true }
        do {
            let response: JikanAnimeResponse = try await JikanService.shared.fetch(.discoverPopularity())
            let mapped = response.data.map { Anime.fromJikan($0) }
            await MainActor.run {
                popularAnime = mapped
                loadingPopular = false
            }
        } catch {
            await MainActor.run { loadingPopular = false }
        }
    }

    // MARK: Search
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

    private func performSearch(query:String) async {
        await MainActor.run {
            isSearching = true
            searchError = nil
        }

        do {
            let response = try await JikanService.shared.searchAnime(query: query)
            let mapped = response.data.map { Anime.fromJikan($0) }
            print("Quiz search for '\(query)' returned \(mapped.count) results")
            await MainActor.run {
                searchResults = mapped
                isSearching = false
            }
        } catch {
            print("Quiz search error for '\(query)':", error)
            await MainActor.run {
                searchError = "Couldn't fetch results"
                isSearching = false
            }
        }
    }

    // MARK: Recommendation
    private func generateRecommendationsFromSelected() async {
        guard !selectedAnime.isEmpty else { return }

        await MainActor.run {
            isGenerating = true
            generationError = nil
        }

        // Extract genres and themes from selected anime
        var genreSet = Set<String>()
        var themeSet = Set<String>()

        for a in selectedAnime {
            if let g = a.genres { genreSet.formUnion(g) }
            if let t = a.themes { themeSet.formUnion(t) }
        }
        
        print("🎯 Selected \(selectedAnime.count) anime")
        fflush(stdout)
        print("🎯 Genres: \(genreSet)")
        fflush(stdout)
        print("🎯 Themes: \(themeSet)")
        fflush(stdout)

        // Update persistent profile (for future use)
        let _ = TasteProfileStore.shared.applySelections(
            genres: genreSet,
            themes: themeSet,
            demographics: []
        )

        // Use advanced recommendation engine
        let recommendations = await RecommendationEngine.generateRecommendations(
            selectedAnime: selectedAnime,
            selectedGenres: genreSet,
            selectedThemes: themeSet
        )
        
        // Calculate what will actually be shown in the app (matching TasteQuizResultsView logic)
        let currentYear = Calendar.current.component(.year, from: Date())
        let profile = TasteProfileStore.shared.currentProfile()
        
        struct Scored {
            let anime: Anime
            let score: Double
        }
        
        let scored: [Scored] = recommendations.map { anime in
            let tasteScore = profile.score(for: anime)
            let year = anime.airYear ?? 0
            let recencyBoost: Double
            if year >= currentYear - 1 {
                recencyBoost = 2.0
            } else if year >= currentYear - 3 {
                recencyBoost = 1.2
            } else if year >= 2015 {
                recencyBoost = 0.5
            } else {
                recencyBoost = 0.0
            }
            let popularityRank = anime.popularityRank ?? 9999
            let popularityBoost = max(0, 2000 - Double(popularityRank)) / 2000.0
            let total = tasteScore + recencyBoost + popularityBoost
            return Scored(anime: anime, score: total)
        }
        
        let filtered = scored.filter { item in
            let year = item.anime.airYear ?? 0
            let pop = item.anime.popularityRank ?? 9999
            return year >= 2010 || pop <= 1500
        }
        
        let finalList = filtered
            .sorted { $0.score > $1.score }
            .prefix(10)
            .map { $0.anime }
        
        print("✅ Generated \(recommendations.count) recommendations")
        fflush(stdout)
        if !finalList.isEmpty {
            print("📊 Top 5 recommendations (as shown in app):")
            fflush(stdout)
            for (idx, anime) in finalList.prefix(5).enumerated() {
                print("   \(idx + 1). \(anime.title) - Genres: \(anime.genres?.joined(separator: ", ") ?? "none")")
                fflush(stdout)
            }
        }

        await MainActor.run {
            self.recommendations = recommendations
            self.isGenerating = false
            self.showResults = true
        }
    }
}

// MARK: - Poster cell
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

                    CachedAsyncImage(url: URL(string: anime.imageUrl)) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        ProgressView()
                    }
                    .frame(width: posterWidth, height: posterHeight)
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
