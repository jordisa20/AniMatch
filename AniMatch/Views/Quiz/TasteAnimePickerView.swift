//
//  TasteAnimePickerView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/5/25.
//

import SwiftUI

/// Step 1 for “I’ve watched anime before”:
/// User picks 3–5 anime they like from curated rails + search,
/// then we update their TasteProfile, generate recs, and push results.
struct TasteAnimePickerView: View {

    // MARK: - Config

    /// You can tweak this if needed, but we agreed on 3–5.
    let minSelection: Int = 3
    let maxSelection: Int = 5

    // MARK: - Search State

    @StateObject private var debouncer = Debouncer()

    @State private var searchResults: [Anime] = []
    @State private var isSearching: Bool = false
    @State private var searchError: String? = nil
    @State private var hasSearchedOnce: Bool = false

    private var debouncedQuery: String {
        debouncer.debouncedText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: - Curated Rails

    /// A curated group/category.
    private struct Rail: Identifiable {
        let id = UUID()
        let key: String       // used as dictionary key
        let title: String
        let subtitle: String
        let seedTitles: [String]
    }

    /// All curated rails we want to show.
    /// These are the “big”, beginner-friendly, and iconic shows you listed.
    private let rails: [Rail] = [
        Rail(
            key: "beginner",
            title: "Beginner Essentials",
            subtitle: "Perfect if you’re newer to anime.",
            seedTitles: [
                "Attack on Titan",
                "My Hero Academia",
                "Demon Slayer: Kimetsu no Yaiba",
                "Jujutsu Kaisen",
                "Spy x Family",
                "Blue Lock",
                "Haikyuu!!",
                "Chainsaw Man"
            ]
        ),
        Rail(
            key: "shonenPower",
            title: "Shonen Powerhouses",
            subtitle: "Iconic long-runners and hype series.",
            seedTitles: [
                "Naruto",
                "Naruto: Shippuden",
                "One Piece",
                "Dragon Ball Z",
                "Bleach",
                "Hunter x Hunter (2011)",
                "Black Clover",
                "Solo Leveling",
                "Kaiju No. 8",
                "Mashle"
            ]
        ),
        Rail(
            key: "criticallyAcclaimed",
            title: "Critically Acclaimed",
            subtitle: "Highly rated and fan-favorite series.",
            seedTitles: [
                "Fullmetal Alchemist: Brotherhood",
                "Steins;Gate",
                "Death Note",
                "Monster",
                "Violet Evergarden",
                "Your Lie in April",
                "Cyberpunk: Edgerunners",
                "Vinland Saga"
            ]
        ),
        Rail(
            key: "isekaiFantasy",
            title: "Isekai & Fantasy",
            subtitle: "Other worlds, magic, and big adventures.",
            seedTitles: [
                "Sword Art Online",
                "That Time I Got Reincarnated as a Slime",
                "Re:Zero − Starting Life in Another World",
                "Overlord",
                "Mushoku Tensei: Jobless Reincarnation",
                "Konosuba: God's Blessing on This Wonderful World!",
                "The Rising of the Shield Hero"
            ]
        ),
        Rail(
            key: "comedyChill",
            title: "Comedy & Chill",
            subtitle: "Light, funny, and good vibes.",
            seedTitles: [
                "Kaguya-sama: Love is War",
                "Komi Can't Communicate",
                "Nichijou",
                "Bocchi the Rock!",
                "Toradora!",
                "Rent-a-Girlfriend",
                "The Devil Is a Part-Timer!"
            ]
        ),
        Rail(
            key: "darkIntense",
            title: "Dark & Intense",
            subtitle: "Heavier themes, higher stakes.",
            seedTitles: [
                "Tokyo Ghoul",
                "Parasyte -the maxim-",
                "Devilman: Crybaby",
                "Made in Abyss",
                "Psycho-Pass",
                "86 Eighty-Six"
            ]
        )
    ]

    /// Loaded anime per rail key.
    @State private var railAnime: [String: [Anime]] = [:]
    @State private var railsLoading: Bool = false

    // MARK: - Selection State

    @State private var selectedAnime: [Anime] = []

    private var selectionCountText: String {
        "\(selectedAnime.count)/\(maxSelection) selected"
    }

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

    // MARK: - Results Navigation

    @State private var recommendations: [Anime] = []
    @State private var isGenerating: Bool = false
    @State private var generationError: String? = nil
    @State private var showResults: Bool = false

    // MARK: - Body

    var body: some View {
        ZStack {
            Color.aniBackground.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 16) {

                // Header
                headerSection

                // Search bar
                searchBar

                // Hint about how many to pick
                Text("Pick \(minSelection)–\(maxSelection) anime you already enjoyed. We’ll use them to learn your taste.")
                    .font(.footnote)
                    .foregroundColor(Color.aniSecondaryText)
                    .padding(.horizontal, 4)

                // Content
                contentSection

                // Error if any
                if let error = generationError {
                    Text(error)
                        .font(.footnote)
                        .foregroundColor(.red)
                }

                // Bottom: selection count + continue button
                footerSection
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)

            if isGenerating {
                Color.black.opacity(0.2).ignoresSafeArea()
                ProgressView("Finding anime that match your taste…")
                    .padding()
                    .background(Color.aniCardBackground)
                    .cornerRadius(12)
                    .foregroundColor(Color.aniPrimaryText)
            }
        }
        // Initial load of curated rails
        .task {
            await loadRailsIfNeeded()
        }
        // React to debounced search text (iOS 17-friendly onChange)
        .onChange(of: debouncer.debouncedText) { _, _ in
            Task {
                await handleDebouncedQueryChange()
            }
        }
        // ✅ You can go back to the “Have you watched anime before?” screen
        .navigationBarTitleDisplayMode(.inline)
        // Push results when ready
        .navigationDestination(isPresented: $showResults) {
            TasteQuizResultsView(recommendations: recommendations)
        }
    }

    // MARK: - Subviews

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Pick Anime You Like")
                .font(.title.bold())
                .foregroundColor(Color.aniPrimaryText)

            Text("This helps AniMatch understand your baseline taste.")
                .font(.callout)
                .foregroundColor(Color.aniSecondaryText)
        }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(Color.aniSecondaryText)

                TextField("Search anime (e.g. Naruto, Solo Leveling)…", text: $debouncer.text)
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
    }

    @ViewBuilder
    private var contentSection: some View {
        if !debouncedQuery.isEmpty {
            // 🔍 Search mode
            searchResultsSection
        } else {
            // 🌟 Curated rails mode
            curatedRailsSection
        }
    }

    // MARK: - Curated Rails

    private var curatedRailsSection: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {

                if railsLoading && railAnime.isEmpty {
                    VStack(spacing: 10) {
                        ProgressView("Loading popular anime…")
                            .foregroundColor(Color.aniPrimaryText)
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 32)
                } else {
                    ForEach(rails) { rail in
                        if let animes = railAnime[rail.key], !animes.isEmpty {
                            railSection(rail, animes: animes)
                        }
                    }
                }
            }
            .padding(.bottom, 12)
        }
    }

    private func railSection(_ rail: Rail, animes: [Anime]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(rail.title)
                .font(.headline)
                .foregroundColor(Color.aniPrimaryText)

            Text(rail.subtitle)
                .font(.caption)
                .foregroundColor(Color.aniSecondaryText)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(animes) { anime in
                        SelectableAnimePoster(
                            anime: anime,
                            isSelected: isSelected(anime)
                        ) {
                            toggleSelection(anime)
                        }
                    }
                }
                .padding(.vertical, 6)
            }
        }
    }

    // MARK: - Search Results

    @ViewBuilder
    private var searchResultsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if isSearching {
                ProgressView("Searching…")
                    .foregroundColor(Color.aniPrimaryText)
                    .padding(.top, 16)
            }

            if let error = searchError {
                Text(error)
                    .font(.footnote)
                    .foregroundColor(.red)
            }

            ScrollView(showsIndicators: false) {
                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 12),
                        GridItem(.flexible(), spacing: 12)
                    ],
                    spacing: 16
                ) {
                    ForEach(searchResults) { anime in
                        SelectableAnimePoster(
                            anime: anime,
                            isSelected: isSelected(anime)
                        ) {
                            toggleSelection(anime)
                        }
                    }
                }
                .padding(.top, 8)
                .padding(.bottom, 12)
            }

            if hasSearchedOnce && searchResults.isEmpty && !isSearching {
                Text("No results for \"\(debouncedQuery)\". Try another title.")
                    .font(.footnote)
                    .foregroundColor(Color.aniSecondaryText)
            }
        }
    }

    // MARK: - Footer

    private var footerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(selectionCountText)
                .font(.footnote)
                .foregroundColor(
                    canContinue
                    ? Color.aniSecondaryText
                    : Color.red.opacity(0.8)
                )

            Button {
                Task {
                    await generateRecommendationsFromSelected()
                }
            } label: {
                Text(canContinue
                     ? "See My Matches"
                     : "Pick \(minSelection)–\(maxSelection) anime to continue"
                )
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(
                    canContinue
                    ? Color.aniAccent
                    : Color.aniAccent.opacity(0.4)
                )
                .cornerRadius(14)
            }
            .disabled(!canContinue || isGenerating)
        }
        .padding(.bottom, 12)
    }

    // MARK: - Data Loading for Rails

    private func loadRailsIfNeeded() async {
        if !railAnime.isEmpty { return }

        await MainActor.run {
            railsLoading = true
        }

        var newRailAnime: [String: [Anime]] = [:]

        // For each rail, for each seed title, call Jikan search and keep the top result.
        for rail in rails {
            var railList: [Anime] = []

            for title in rail.seedTitles {
                do {
                    let response = try await JikanService.shared.searchAnime(query: title)
                    if let first = response.data.first {
                        let mapped = Anime.fromJikan(first)
                        // Avoid duplicates by id
                        if !railList.contains(where: { $0.id == mapped.id }) {
                            railList.append(mapped)
                        }
                    }
                } catch {
                    // If one title fails, just skip it; don't break the whole rail.
                    print("Failed to fetch seed \(title):", error)
                }
            }

            newRailAnime[rail.key] = railList
        }

        await MainActor.run {
            self.railAnime = newRailAnime
            self.railsLoading = false
        }
    }

    private func handleDebouncedQueryChange() async {
        let query = debouncedQuery

        if query.isEmpty {
            await MainActor.run {
                isSearching = false
                searchError = nil
                hasSearchedOnce = false
                searchResults = []
            }
            return
        }

        await performSearch(query: query)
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
                self.searchResults = mapped
                self.isSearching = false
            }
        } catch {
            print("Taste quiz search error:", error)
            await MainActor.run {
                self.searchError = "Couldn’t fetch search results. Try again."
                self.isSearching = false
            }
        }
    }

    // MARK: - Recommendation Logic (experienced users)

    private func generateRecommendationsFromSelected() async {
        guard !selectedAnime.isEmpty, !isGenerating else { return }

        await MainActor.run {
            isGenerating = true
            generationError = nil
        }

        // 1) Build genre + theme sets from the selected anime
        var genreSet = Set<String>()
        var themeSet = Set<String>()

        for anime in selectedAnime {
            if let genres = anime.genres {
                genreSet.formUnion(genres)
            }
            if let themes = anime.themes {
                themeSet.formUnion(themes)
            }
        }

        // 2) Update persistent TasteProfile
        let updatedProfile = TasteProfileStore.shared.applySelections(
            genres: genreSet,
            themes: themeSet,
            demographics: []
        )

        // 3) Build keywords from the *updated* profile
        let keywords = updatedProfile.topKeywords(limit: 8)
        let query = keywords.isEmpty
            ? "anime"
            : keywords.joined(separator: " ")

        do {
            // 4) Hit Jikan with the taste-based query
            let response = try await JikanService.shared.searchAnime(query: query)
            var mapped = response.data.map { Anime.fromJikan($0) }

            // 5) Remove anime the user already picked
            let selectedIDs = Set(selectedAnime.map { $0.id })
            mapped.removeAll { selectedIDs.contains($0.id) }

            // 6) Save quiz result to Firestore
            TasteQuizResultStore.shared.saveLastQuiz(
                selectedGenres: Array(genreSet),
                selectedThemes: Array(themeSet),
                selectedDemographics: [],
                likedAnimeTitles: selectedAnime.map { $0.title },
                recommendations: mapped
            )

            await MainActor.run {
                self.recommendations = mapped
                self.isGenerating = false
                self.showResults = true
            }
        } catch {
            print("Experienced taste rec error:", error)
            await MainActor.run {
                self.generationError = "Couldn’t fetch anime for those picks. Try again."
                self.isGenerating = false
            }
        }
    }
}

// MARK: - Selectable Poster Card (vertical, consistent size)

private struct SelectableAnimePoster: View {
    let anime: Anime
    let isSelected: Bool
    let onTap: () -> Void

    // Vertical poster size (similar to SearchGridCard)
    private var posterWidth: CGFloat {
        UIScreen.main.bounds.width * 0.38
    }
    private var posterHeight: CGFloat {
        UIScreen.main.bounds.width * 0.56
    }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {

                ZStack(alignment: .topTrailing) {
                    AsyncImage(url: URL(string: anime.imageUrl)) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                        case .empty:
                            ProgressView()
                        default:
                            Rectangle().fill(Color.aniCardBackground)
                        }
                    }
                    .aspectRatio(2/3, contentMode: .fill)   // 🔥 forces vertical poster shape
                    .frame(width: 140, height: 210)         // 🔥 consistent poster size
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .clipped()

                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.title3)
                            .foregroundColor(.aniAccent)
                            .padding(6)
                            .background(Color.black.opacity(0.35))
                            .clipShape(Circle())
                            .offset(x: -4, y: 4)
                    }
                }

                Text(anime.title)
                    .font(.callout.weight(.semibold))
                    .foregroundColor(Color.aniPrimaryText)
                    .lineLimit(2)
                    .frame(width: posterWidth, alignment: .leading)
            }
        }
        .buttonStyle(.plain)
    }
}
