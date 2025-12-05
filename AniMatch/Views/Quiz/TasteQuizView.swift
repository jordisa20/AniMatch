//
//  TasteQuizView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/5/25.
//

import SwiftUI

// MARK: - Main Taste Quiz View

struct TasteQuizView: View {

    // Overall flow state
    private enum Step {
        case intro
        case returningPicker
        case newToAnime
    }

    @State private var step: Step = .intro

    // Shared recommendation state
    @State private var isGenerating: Bool = false
    @State private var errorMessage: String? = nil
    @State private var recommendations: [Anime] = []
    @State private var showResults: Bool = false

    // Returning user state
    @StateObject private var debouncer = Debouncer()
    @State private var searchResults: [Anime] = []
    @State private var isSearching: Bool = false
    @State private var trending: [Anime] = []
    @State private var trendingLoaded = false

    @State private var selectedSeeds: [TasteSeed] = []

    // New-to-anime state
    @State private var selectedShowTypes: Set<String> = []
    @State private var selectedStoryVibes: Set<String> = []
    @State private var selectedTones: Set<String> = []

    // Selection limits
    private let minSelectedShows = 3
    private let maxSelectedShows = 5

    // MARK: - Derived

    private var canContinueReturning: Bool {
        selectedSeeds.count >= minSelectedShows && selectedSeeds.count <= maxSelectedShows
    }

    private var canContinueNew: Bool {
        !selectedShowTypes.isEmpty &&
        !selectedStoryVibes.isEmpty &&
        !selectedTones.isEmpty
    }

    var body: some View {
        ZStack {
            Color.aniBackground.ignoresSafeArea()

            Group {
                switch step {
                case .intro:
                    introStep
                case .returningPicker:
                    returningAnimePickerStep
                case .newToAnime:
                    newToAnimeStep
                }
            }
        }
        .navigationBarBackButtonHidden(true)   // no back arrow to Home
        .navigationDestination(isPresented: $showResults) {
            TasteQuizResultsView(recommendations: recommendations)
        }
        .onChange(of: debouncer.debouncedText) {
            let query = debouncer.debouncedText.trimmingCharacters(in: .whitespacesAndNewlines)
            Task { await handleSearch(query: query) }
        }
        .task {
            // Preload trending the first time view appears
            if !trendingLoaded {
                await loadTrending()
            }
        }
    }
}

// MARK: - Intro Step

extension TasteQuizView {

    private var introStep: some View {
        VStack(spacing: 28) {
            Spacer(minLength: 40)

            VStack(spacing: 10) {
                Text("Let’s Find Your Next Anime")
                    .font(.largeTitle.bold())
                    .foregroundColor(Color.aniPrimaryText)
                    .multilineTextAlignment(.center)

                Text("We’ll ask a couple quick questions and then recommend anime that match your taste.")
                    .font(.callout)
                    .foregroundColor(Color.aniSecondaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }

            VStack(alignment: .leading, spacing: 18) {
                Text("Have you watched anime before?")
                    .font(.headline)
                    .foregroundColor(Color.aniPrimaryText)

                Button {
                    step = .returningPicker
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Yes, I’ve watched anime")
                                .font(.system(size: 16, weight: .semibold))
                            Text("Recommend based on shows I already like.")
                                .font(.caption)
                                .foregroundColor(Color.aniSecondaryText)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(Color.aniSecondaryText)
                    }
                    .padding()
                    .background(Color.aniCardBackground)
                    .cornerRadius(14)
                }

                Button {
                    step = .newToAnime
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("No, I’m new to anime")
                                .font(.system(size: 16, weight: .semibold))
                            Text("Match me based on the shows and stories I already like.")
                                .font(.caption)
                                .foregroundColor(Color.aniSecondaryText)
                        }
                        Spacer()
                        Image(systemName: "sparkles")
                            .foregroundColor(Color.aniAccent)
                    }
                    .padding()
                    .background(Color.aniCardBackground)
                    .cornerRadius(14)
                }
            }
            .padding(.horizontal, 20)

            Spacer()

            if let error = errorMessage {
                Text(error)
                    .font(.footnote)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
            }
        }
    }
}

// MARK: - Returning Anime Fans: Picker Step

extension TasteQuizView {

    /// Main picker step for users who already watch anime.
    private var returningAnimePickerStep: some View {
        VStack(spacing: 12) {

            // Header
            VStack(alignment: .leading, spacing: 6) {
                Text("Pick a Few Anime You Like")
                    .font(.title.bold())
                    .foregroundColor(Color.aniPrimaryText)

                Text("Choose 3–5 shows that match your taste. We’ll learn your vibe and recommend similar (or slightly new) picks.")
                    .font(.callout)
                    .foregroundColor(Color.aniSecondaryText)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)

            // Search bar
            searchBarReturning
                .padding(.horizontal, 20)

            // Content
            if isSearching {
                searchResultsSection
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 24) {

                        if !trending.isEmpty {
                            trendingSection
                        }

                        beginnerEssentialsSection
                        shonenPowerhousesSection
                        criticallyAcclaimedSection
                        isekaiFantasySection
                        comedyFeelGoodSection
                        darkIntenseSection

                        Spacer(minLength: 80)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                }
            }

            // Sticky footer
            footerReturning
        }
    }

    // MARK: Search bar for returning flow

    private var searchBarReturning: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(Color.aniSecondaryText)

                TextField("Search anime (e.g. Naruto, Jujutsu Kaisen)…", text: $debouncer.text)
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

    // MARK: Search results list

    private var searchResultsSection: some View {
        ZStack {
            Color.aniBackground.ignoresSafeArea()

            if isGenerating {
                ProgressView("Searching anime…")
                    .foregroundColor(Color.aniPrimaryText)
            } else if searchResults.isEmpty {
                VStack(spacing: 10) {
                    Text("No Results")
                        .font(.headline)
                        .foregroundColor(Color.aniPrimaryText)
                    Text("Try a different title or spelling.")
                        .font(.caption)
                        .foregroundColor(Color.aniSecondaryText)
                }
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 12) {
                        ForEach(searchResults) { anime in
                            let seed = TasteSeed.fromAnime(anime)
                            TasteAnimeRow(anime: anime,
                                          isSelected: selectedSeeds.contains(seed)) {
                                toggleSeed(seed)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 80)
                }
            }
        }
    }

    // MARK: Footer

    private var footerReturning: some View {
        VStack(spacing: 8) {
            Text("\(selectedSeeds.count) of \(minSelectedShows)–\(maxSelectedShows) selected")
                .font(.caption)
                .foregroundColor(
                    canContinueReturning ? Color.aniSecondaryText : Color.red.opacity(0.8)
                )

            Button {
                Task { await generateForReturningUsers() }
            } label: {
                HStack {
                    if isGenerating {
                        ProgressView()
                            .tint(.white)
                    }
                    Text(isGenerating ? "Finding your matches…" : "See My Matches")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(canContinueReturning && !isGenerating
                            ? Color.aniAccent
                            : Color.aniAccent.opacity(0.4))
                .foregroundColor(.white)
                .cornerRadius(14)
            }
            .disabled(!canContinueReturning || isGenerating)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 16)
        .background(
            Color.aniBackground
                .opacity(0.98)
                .ignoresSafeArea(edges: .bottom)
        )
    }

    // MARK: - Sections (curated)

    private var beginnerEssentialsSection: some View {
        TasteSeedSection(
            title: "Beginner Essentials",
            subtitle: "Perfect if you’re still getting into anime.",
            seeds: TasteSeedLibrary.beginnerEssentials,
            selected: selectedSeeds,
            onToggle: toggleSeed
        )
    }

    private var shonenPowerhousesSection: some View {
        TasteSeedSection(
            title: "Shonen Powerhouses",
            subtitle: "Big, hype battle shows everyone talks about.",
            seeds: TasteSeedLibrary.shonenPowerhouses,
            selected: selectedSeeds,
            onToggle: toggleSeed
        )
    }

    private var criticallyAcclaimedSection: some View {
        TasteSeedSection(
            title: "Critically Acclaimed Must-Watch",
            subtitle: "Peak storytelling and fan-favorites.",
            seeds: TasteSeedLibrary.criticallyAcclaimed,
            selected: selectedSeeds,
            onToggle: toggleSeed
        )
    }

    private var isekaiFantasySection: some View {
        TasteSeedSection(
            title: "Isekai & Fantasy Hits",
            subtitle: "Reincarnation, other worlds, and magic adventures.",
            seeds: TasteSeedLibrary.isekaiFantasy,
            selected: selectedSeeds,
            onToggle: toggleSeed
        )
    }

    private var comedyFeelGoodSection: some View {
        TasteSeedSection(
            title: "Comedy & Feel-Good",
            subtitle: "Light, funny, and cozy energy.",
            seeds: TasteSeedLibrary.comedyFeelGood,
            selected: selectedSeeds,
            onToggle: toggleSeed
        )
    }

    private var darkIntenseSection: some View {
        TasteSeedSection(
            title: "Dark, Intense & Emotional",
            subtitle: "High stakes, heavy themes, big emotions.",
            seeds: TasteSeedLibrary.darkIntense,
            selected: selectedSeeds,
            onToggle: toggleSeed
        )
    }

    private var trendingSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Trending Now")
                .font(.title3.weight(.semibold))
                .foregroundColor(Color.aniPrimaryText)

            Text("Popular right now across anime fans.")
                .font(.footnote)
                .foregroundColor(Color.aniSecondaryText)

            LazyVGrid(columns: [GridItem(.flexible()),
                                 GridItem(.flexible())],
                      spacing: 14) {

                ForEach(trending) { anime in
                    let seed = TasteSeed.fromAnime(anime)
                    TasteAnimeGridCard(
                        anime: anime,
                        isSelected: selectedSeeds.contains(seed)
                    ) {
                        toggleSeed(seed)
                    }
                }
            }
        }
    }

    // MARK: - Helpers

    private func toggleSeed(_ seed: TasteSeed) {
        if selectedSeeds.contains(seed) {
            selectedSeeds.removeAll { $0 == seed }
        } else {
            guard selectedSeeds.count < maxSelectedShows else { return }
            selectedSeeds.append(seed)
        }
    }
}

// MARK: - New to Anime Flow

extension TasteQuizView {

    private var newToAnimeStep: some View {
        VStack(spacing: 16) {

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {

                    Text("Tell Us What You’re Into")
                        .font(.title.bold())
                        .foregroundColor(Color.aniPrimaryText)
                        .padding(.top, 12)

                    // Q1: Show types
                    VStack(alignment: .leading, spacing: 8) {
                        Text("What kind of shows do you normally watch?")
                            .font(.headline)
                            .foregroundColor(Color.aniPrimaryText)

                        Text("Pick a few that match your usual taste.")
                            .font(.caption)
                            .foregroundColor(Color.aniSecondaryText)

                        FlexibleChipGroup(
                            options: NewUserOptions.showTypes,
                            selected: $selectedShowTypes
                        )
                    }

                    // Q2: Story vibe
                    VStack(alignment: .leading, spacing: 8) {
                        Text("What kind of story sounds most interesting right now?")
                            .font(.headline)
                            .foregroundColor(Color.aniPrimaryText)

                        FlexibleChipGroup(
                            options: NewUserOptions.storyVibes,
                            selected: $selectedStoryVibes
                        )
                    }

                    // Q3: Tone / mood
                    VStack(alignment: .leading, spacing: 8) {
                        Text("What tone are you in the mood for?")
                            .font(.headline)
                            .foregroundColor(Color.aniPrimaryText)

                        FlexibleChipGroup(
                            options: NewUserOptions.tones,
                            selected: $selectedTones
                        )
                    }

                    if let error = errorMessage {
                        Text(error)
                            .font(.footnote)
                            .foregroundColor(.red)
                    }

                    Spacer(minLength: 80)
                }
                .padding(.horizontal, 20)
                .padding(.top, 4)
            }

            // Footer
            VStack(spacing: 8) {
                Button {
                    Task { await generateForNewUsers() }
                } label: {
                    HStack {
                        if isGenerating {
                            ProgressView()
                                .tint(.white)
                        }
                        Text(isGenerating ? "Finding your matches…" : "See My Matches")
                            .font(.headline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(canContinueNew && !isGenerating
                                ? Color.aniAccent
                                : Color.aniAccent.opacity(0.4))
                    .foregroundColor(.white)
                    .cornerRadius(14)
                }
                .disabled(!canContinueNew || isGenerating)

                Text("We’ll recommend beginner-friendly anime that match your vibe.")
                    .font(.caption2)
                    .foregroundColor(Color.aniSecondaryText)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
            .background(
                Color.aniBackground
                    .opacity(0.98)
                    .ignoresSafeArea(edges: .bottom)
            )
        }
    }
}

// MARK: - Data / Networking Logic

extension TasteQuizView {

    private func loadTrending() async {
        do {
            let response: JikanAnimeResponse = try await JikanService.shared.fetch(.topAnime)
            let animes = response.data.map { Anime.fromJikan($0) }
            await MainActor.run {
                self.trending = Array(animes.prefix(20))
                self.trendingLoaded = true
            }
        } catch {
            print("Failed to load trending anime:", error)
        }
    }

    private func handleSearch(query: String) async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            await MainActor.run {
                self.isSearching = false
                self.searchResults = []
            }
            return
        }

        await MainActor.run {
            self.isSearching = true
            self.isGenerating = true
            self.errorMessage = nil
        }

        do {
            let response = try await JikanService.shared.searchAnime(query: trimmed)
            let mapped = response.data.map { Anime.fromJikan($0) }
            await MainActor.run {
                self.searchResults = mapped
                self.isGenerating = false
            }
        } catch {
            print("Search error:", error)
            await MainActor.run {
                self.errorMessage = "Couldn’t fetch search results. Try again."
                self.isGenerating = false
            }
        }
    }

    // Returning users: build profile from seeds + fetch matches

    private func generateForReturningUsers() async {
        guard canContinueReturning, !isGenerating else { return }

        await MainActor.run {
            isGenerating = true
            errorMessage = nil
        }

        // Aggregate genres/themes/demographics from selected seeds
        var genres = Set<String>()
        var themes = Set<String>()
        var demos  = Set<String>()

        for seed in selectedSeeds {
            genres.formUnion(seed.genres)
            themes.formUnion(seed.themes)
            if let d = seed.demographic {
                demos.insert(d)
            }
        }

        // Update persistent profile
        let profile = TasteProfileStore.shared.applySelections(
            genres: genres,
            themes: themes,
            demographics: demos
        )

        // Use top keywords from profile to query Jikan
        let keywords = profile.topKeywords(limit: 6)
        if keywords.isEmpty {
            await MainActor.run {
                self.errorMessage = "We couldn’t read your taste. Try picking different shows."
                self.isGenerating = false
            }
            return
        }

        await fetchRecommendations(using: profile, keywords: keywords)
    }

    // New users: map their choices into a "virtual" profile and reuse same pipeline

    private func generateForNewUsers() async {
        guard canContinueNew, !isGenerating else { return }

        await MainActor.run {
            isGenerating = true
            errorMessage = nil
        }

        // Map “normal show” choices into pseudo anime genres/themes
        var genres = Set<String>()
        var themes = Set<String>()
        var demos  = Set<String>()

        // Show types → coarse genres
        for choice in selectedShowTypes {
            switch choice {
            case "Action / Superhero":
                genres.formUnion(["Action", "Shounen"])
            case "Romance / Drama":
                genres.formUnion(["Romance", "Drama"])
            case "Comedy / Sitcom":
                genres.formUnion(["Comedy", "Slice of Life"])
            case "Sci-Fi / Fantasy":
                genres.formUnion(["Sci-Fi", "Fantasy"])
            case "Mystery / Thriller":
                genres.formUnion(["Mystery", "Suspense"])
            case "Slice of Life / Chill":
                genres.formUnion(["Slice of Life"])
            case "Horror / Supernatural":
                genres.formUnion(["Horror", "Supernatural"])
            default:
                break
            }
        }

        // Story vibes → themes
        for vibe in selectedStoryVibes {
            switch vibe {
            case "Big adventure with a journey":
                themes.insert("Adventure")
            case "Character becoming stronger over time":
                themes.insert("Training Arc")
                genres.insert("Shounen")
            case "Cozy everyday life":
                themes.insert("Iyashikei")
                genres.insert("Slice of Life")
            case "Emotional, dramatic story":
                themes.insert("Drama")
            case "Romantic tension and relationships":
                themes.insert("Romance")
            case "Dark mystery or psychological":
                themes.insert("Psychological")
                themes.insert("Mystery")
            case "Exploring a sci-fi world":
                genres.insert("Sci-Fi")
                themes.insert("Space")
            default:
                break
            }
        }

        // Tone
        for tone in selectedTones {
            switch tone {
            case "Light & fun":
                themes.insert("Gag Humor")
            case "Balanced mix":
                break
            case "Dark & intense":
                themes.insert("Gore")
                themes.insert("Suspense")
            case "Emotional / tearjerker":
                themes.insert("Tragedy")
                themes.insert("Drama")
            case "Slow & thoughtful":
                themes.insert("Psychological")
            default:
                break
            }
        }

        var profile = TasteProfile.empty
        profile.applySelections(genres: genres, themes: themes, demographics: demos)
        TasteProfileStore.shared.save(profile)

        let keywords = profile.topKeywords(limit: 6)
        if keywords.isEmpty {
            await MainActor.run {
                self.errorMessage = "We couldn’t understand your taste. Try selecting a few more options."
                self.isGenerating = false
            }
            return
        }

        await fetchRecommendations(using: profile, keywords: keywords)
    }

    // Shared recommendation fetch

    private func fetchRecommendations(using profile: TasteProfile, keywords: [String]) async {
        do {
            let jikanResults = try await JikanService.shared.searchAnime(keywords: keywords)
            var mapped = jikanResults.map { Anime.fromJikan($0) }

            // Sort by taste score, then MAL score, then year
            mapped = mapped.sorted { a, b in
                let sa = profile.score(for: a)
                let sb = profile.score(for: b)
                if sa != sb { return sa > sb }

                let ma = a.malScore ?? 0
                let mb = b.malScore ?? 0
                if ma != mb { return ma > mb }

                let ya = a.airYear ?? 0
                let yb = b.airYear ?? 0
                return ya > yb
            }

            let top = Array(mapped.prefix(30))

            await MainActor.run {
                self.recommendations = top
                self.isGenerating = false
                self.showResults = true
            }
        } catch {
            print("TasteQuizView recommendation error:", error)
            await MainActor.run {
                self.errorMessage = "We couldn’t fetch matches right now. Please try again."
                self.isGenerating = false
            }
        }
    }
}

// MARK: - Supporting Types for Returning Flow

/// Simple seed object that represents a show choice in the quiz.
/// It can come from a curated list OR from Jikan search / trending.
struct TasteSeed: Identifiable, Hashable {
    let id: String
    let title: String
    let genres: [String]
    let themes: [String]
    let demographic: String?

    static func == (lhs: TasteSeed, rhs: TasteSeed) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func fromAnime(_ anime: Anime) -> TasteSeed {
        TasteSeed(
            id: anime.id,
            title: anime.title,
            genres: anime.genres ?? [],
            themes: anime.themes ?? [],
            demographic: nil
        )
    }
}

/// Curated sections for returning users.
enum TasteSeedLibrary {

    static let beginnerEssentials: [TasteSeed] = [
        TasteSeed(id: "spyxfamily", title: "Spy x Family",
                  genres: ["Comedy", "Action"], themes: ["Family"], demographic: "Shounen"),
        TasteSeed(id: "haikyuu", title: "Haikyuu!!",
                  genres: ["Sports"], themes: ["Team Sports", "Friendship"], demographic: "Shounen"),
        TasteSeed(id: "yourlieinapril", title: "Your Lie in April",
                  genres: ["Drama", "Romance"], themes: ["Music", "Tragedy"], demographic: "Shounen"),
        TasteSeed(id: "violetevergarden", title: "Violet Evergarden",
                  genres: ["Drama"], themes: ["War", "Tragedy"], demographic: "Shoujo"),
        TasteSeed(id: "horimiya", title: "Horimiya",
                  genres: ["Romance"], themes: ["School"], demographic: "Shounen"),
        TasteSeed(id: "komisan", title: "Komi Can’t Communicate",
                  genres: ["Comedy", "Slice of Life"], themes: ["School"], demographic: "Shounen"),
        TasteSeed(id: "promisedneverland", title: "The Promised Neverland (S1)",
                  genres: ["Horror", "Mystery"], themes: ["Survival"], demographic: "Shounen"),
        TasteSeed(id: "blueexorcist", title: "Blue Exorcist",
                  genres: ["Action", "Supernatural"], themes: ["Exorcism"], demographic: "Shounen"),
        TasteSeed(id: "bluelock", title: "Blue Lock",
                  genres: ["Sports"], themes: ["High Stakes Game"], demographic: "Shounen"),
        TasteSeed(id: "aot", title: "Attack on Titan",
                  genres: ["Action"], themes: ["War", "Survival"], demographic: "Shounen")
    ]

    static let shonenPowerhouses: [TasteSeed] = [
        TasteSeed(id: "naruto", title: "Naruto",
                  genres: ["Action"], themes: ["Ninja", "Training Arc"], demographic: "Shounen"),
        TasteSeed(id: "onepiece", title: "One Piece",
                  genres: ["Action", "Adventure"], themes: ["Pirates", "Adventure"], demographic: "Shounen"),
        TasteSeed(id: "bleach", title: "Bleach",
                  genres: ["Action", "Supernatural"], themes: ["Shinigami"], demographic: "Shounen"),
        TasteSeed(id: "demonslayer", title: "Demon Slayer",
                  genres: ["Action"], themes: ["Demons"], demographic: "Shounen"),
        TasteSeed(id: "jjk", title: "Jujutsu Kaisen",
                  genres: ["Action", "Supernatural"], themes: ["Curses"], demographic: "Shounen"),
        TasteSeed(id: "mha", title: "My Hero Academia",
                  genres: ["Action"], themes: ["Super Power", "School"], demographic: "Shounen"),
        TasteSeed(id: "sololeveling", title: "Solo Leveling",
                  genres: ["Action", "Fantasy"], themes: ["Overpowered MC"], demographic: "Seinen"),
        TasteSeed(id: "kaijuno8", title: "Kaiju No. 8",
                  genres: ["Action"], themes: ["Monsters"], demographic: "Shounen"),
        TasteSeed(id: "mashle", title: "Mashle",
                  genres: ["Comedy", "Fantasy"], themes: ["Magic School"], demographic: "Shounen"),
        TasteSeed(id: "blackclover", title: "Black Clover",
                  genres: ["Action", "Fantasy"], themes: ["Magic", "Underdog"], demographic: "Shounen"),
        TasteSeed(id: "tokyorevengers", title: "Tokyo Revengers",
                  genres: ["Action"], themes: ["Delinquents", "Time Travel"], demographic: "Shounen")
    ]

    static let criticallyAcclaimed: [TasteSeed] = [
        TasteSeed(id: "hxh", title: "Hunter x Hunter",
                  genres: ["Action", "Adventure"], themes: ["Coming of Age"], demographic: "Shounen"),
        TasteSeed(id: "deathnote", title: "Death Note",
                  genres: ["Mystery", "Supernatural"], themes: ["Psychological"], demographic: "Shounen"),
        TasteSeed(id: "fmab", title: "Fullmetal Alchemist: Brotherhood",
                  genres: ["Action", "Adventure"], themes: ["Alchemy", "War"], demographic: "Shounen"),
        TasteSeed(id: "steinsgate", title: "Steins;Gate",
                  genres: ["Sci-Fi"], themes: ["Time Travel"], demographic: "Seinen"),
        TasteSeed(id: "codegeass", title: "Code Geass",
                  genres: ["Action"], themes: ["Mecha", "War", "Strategy Game"], demographic: "Seinen"),
        TasteSeed(id: "monster", title: "Monster",
                  genres: ["Mystery", "Psychological"], themes: ["Crime"], demographic: "Seinen"),
        TasteSeed(id: "cyberpunk", title: "Cyberpunk: Edgerunners",
                  genres: ["Action", "Sci-Fi"], themes: ["Cyberpunk"], demographic: "Seinen"),
        TasteSeed(id: "vivy", title: "Vivy: Fluorite Eye’s Song",
                  genres: ["Sci-Fi"], themes: ["AI", "Time Travel"], demographic: "Seinen"),
        TasteSeed(id: "erased", title: "Erased",
                  genres: ["Mystery"], themes: ["Time Travel"], demographic: "Seinen"),
        TasteSeed(id: "eightySix", title: "86 -Eighty Six-",
                  genres: ["Action"], themes: ["War", "Mecha"], demographic: "Seinen")
    ]

    static let isekaiFantasy: [TasteSeed] = [
        TasteSeed(id: "sao", title: "Sword Art Online",
                  genres: ["Action", "Fantasy"], themes: ["Video Game"], demographic: "Shounen"),
        TasteSeed(id: "rezero", title: "Re:Zero",
                  genres: ["Fantasy"], themes: ["Isekai", "Time Travel"], demographic: "Seinen"),
        TasteSeed(id: "overlord", title: "Overlord",
                  genres: ["Fantasy"], themes: ["Isekai"], demographic: "Seinen"),
        TasteSeed(id: "slime", title: "That Time I Got Reincarnated as a Slime",
                  genres: ["Fantasy"], themes: ["Reincarnation"], demographic: "Shounen"),
        TasteSeed(id: "konosuba", title: "KonoSuba",
                  genres: ["Comedy", "Fantasy"], themes: ["Isekai"], demographic: "Seinen"),
        TasteSeed(id: "eminence", title: "The Eminence in Shadow",
                  genres: ["Action", "Fantasy"], themes: ["Isekai"], demographic: "Seinen"),
        TasteSeed(id: "danmachi", title: "Is It Wrong to Try to Pick Up Girls in a Dungeon?",
                  genres: ["Fantasy"], themes: ["Dungeon"], demographic: "Shounen"),
        TasteSeed(id: "mushoku", title: "Jobless Reincarnation",
                  genres: ["Fantasy"], themes: ["Reincarnation"], demographic: "Seinen")
    ]

    static let comedyFeelGood: [TasteSeed] = [
        TasteSeed(id: "saiki", title: "The Disastrous Life of Saiki K.",
                  genres: ["Comedy"], themes: ["Super Power"], demographic: "Shounen"),
        TasteSeed(id: "gintama", title: "Gintama",
                  genres: ["Comedy"], themes: ["Parody"], demographic: "Shounen"),
        TasteSeed(id: "nichijou", title: "Nichijou",
                  genres: ["Comedy"], themes: ["Slice of Life"], demographic: "Shounen"),
        TasteSeed(id: "bocchi", title: "Bocchi the Rock!",
                  genres: ["Music", "Slice of Life"], themes: ["Band"], demographic: "Seinen"),
        TasteSeed(id: "grandblue", title: "Grand Blue",
                  genres: ["Comedy"], themes: ["College"], demographic: "Seinen"),
        TasteSeed(id: "kon", title: "K-On!",
                  genres: ["Music", "Slice of Life"], themes: ["School", "Band"], demographic: "Seinen")
    ]

    static let darkIntense: [TasteSeed] = [
        TasteSeed(id: "aot_dark", title: "Attack on Titan",
                  genres: ["Action"], themes: ["War", "Survival"], demographic: "Shounen"),
        TasteSeed(id: "tokyoghoul", title: "Tokyo Ghoul",
                  genres: ["Horror"], themes: ["Supernatural"], demographic: "Seinen"),
        TasteSeed(id: "parasyte", title: "Parasyte",
                  genres: ["Horror"], themes: ["Body Horror"], demographic: "Seinen"),
        TasteSeed(id: "madeinabyss", title: "Made in Abyss",
                  genres: ["Adventure"], themes: ["Exploration", "Dark"], demographic: "Seinen"),
        TasteSeed(id: "hellsparadise", title: "Hell’s Paradise",
                  genres: ["Action"], themes: ["Survival"], demographic: "Shounen"),
        TasteSeed(id: "chainsawman", title: "Chainsaw Man",
                  genres: ["Action"], themes: ["Gore", "Devils"], demographic: "Shounen")
    ]
}

// MARK: - New User Choice Options

enum NewUserOptions {
    static let showTypes: [String] = [
        "Action / Superhero",
        "Romance / Drama",
        "Comedy / Sitcom",
        "Sci-Fi / Fantasy",
        "Mystery / Thriller",
        "Slice of Life / Chill",
        "Horror / Supernatural"
    ]

    static let storyVibes: [String] = [
        "Big adventure with a journey",
        "Character becoming stronger over time",
        "Cozy everyday life",
        "Emotional, dramatic story",
        "Romantic tension and relationships",
        "Dark mystery or psychological",
        "Exploring a sci-fi world"
    ]

    static let tones: [String] = [
        "Light & fun",
        "Balanced mix",
        "Dark & intense",
        "Emotional / tearjerker",
        "Slow & thoughtful"
    ]
}

// MARK: - Reusable UI Components

/// Horizontal section for curated seeds
struct TasteSeedSection: View {
    let title: String
    let subtitle: String
    let seeds: [TasteSeed]
    let selected: [TasteSeed]
    let onToggle: (TasteSeed) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.title3.weight(.semibold))
                .foregroundColor(Color.aniPrimaryText)

            Text(subtitle)
                .font(.footnote)
                .foregroundColor(Color.aniSecondaryText)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(seeds) { seed in
                        let isSelected = selected.contains(seed)
                        TasteSeedChip(seed: seed, isSelected: isSelected) {
                            onToggle(seed)
                        }
                    }
                }
                .padding(.vertical, 4)
            }
        }
    }
}

/// Chip-like card for a seed show
struct TasteSeedChip: View {
    let seed: TasteSeed
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .center, spacing: 6) {
                // Simple "poster" stub: first letter
                ZStack {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.aniCardBackground.opacity(0.9))
                        .frame(width: 30, height: 40)
                    Text(String(seed.title.prefix(1)))
                        .font(.headline)
                        .foregroundColor(Color.aniAccent)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(seed.title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(isSelected ? .white : Color.aniPrimaryText)
                        .lineLimit(2)

                    if !seed.genres.isEmpty {
                        Text(seed.genres.prefix(2).joined(separator: " • "))
                            .font(.caption2)
                            .foregroundColor(isSelected ? .white.opacity(0.9) : Color.aniSecondaryText)
                    }
                }

                Spacer(minLength: 0)
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 10)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.aniAccent : Color.aniCardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        isSelected ? Color.clear : Color.aniAccent.opacity(0.5),
                        lineWidth: 1
                    )
            )
            .shadow(color: isSelected ? Color.aniAccent.opacity(0.2) : .clear,
                    radius: 6, x: 0, y: 3)
        }
        .buttonStyle(.plain)
    }
}

/// Grid card for trending anime (like mini poster)
struct TasteAnimeGridCard: View {
    let anime: Anime
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 6) {
                AsyncImage(url: URL(string: anime.imageUrl)) { phase in
                    switch phase {
                    case .success(let img):
                        img.resizable().scaledToFill()
                    case .empty:
                        ZStack {
                            Color.aniCardBackground
                            ProgressView()
                        }
                    default:
                        Color.aniCardBackground
                    }
                }
                .frame(height: 160)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(isSelected ? Color.aniAccent : Color.clear, lineWidth: 2)
                )

                Text(anime.title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color.aniPrimaryText)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
        }
        .buttonStyle(.plain)
    }
}

/// Row for a search result in the returning flow
struct TasteAnimeRow: View {
    let anime: Anime
    let isSelected: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 12) {
                // Poster
                AsyncImage(url: URL(string: anime.imageUrl)) { phase in
                    switch phase {
                    case .success(let img):
                        img.resizable().scaledToFill()
                    case .empty:
                        Color.aniCardBackground
                    default:
                        Color.aniCardBackground
                    }
                }
                .frame(width: 60, height: 85)
                .clipShape(RoundedRectangle(cornerRadius: 8))

                VStack(alignment: .leading, spacing: 4) {
                    Text(anime.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Color.aniPrimaryText)
                        .lineLimit(2)

                    if let genres = anime.genres, !genres.isEmpty {
                        Text(genres.prefix(2).joined(separator: " • "))
                            .font(.caption2)
                            .foregroundColor(Color.aniSecondaryText)
                    }
                }

                Spacer()

                Image(systemName: isSelected ? "checkmark.circle.fill" : "plus.circle")
                    .foregroundColor(isSelected ? Color.aniAccent : Color.aniSecondaryText)
                    .font(.title3)
            }
            .padding(10)
            .background(Color.aniCardBackground)
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

/// Flexible chip group used in new-to-anime flow
struct FlexibleChipGroup: View {
    let options: [String]
    @Binding var selected: Set<String>

    private let columns: [GridItem] = [
        GridItem(.adaptive(minimum: 120), spacing: 8)
    ]

    var body: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 8) {
            ForEach(options, id: \.self) { option in
                let isOn = selected.contains(option)
                Button {
                    if isOn {
                        selected.remove(option)
                    } else {
                        selected.insert(option)
                    }
                } label: {
                    Text(option)
                        .font(.system(size: 13, weight: .medium))
                        .multilineTextAlignment(.leading)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 999)
                                .fill(isOn ? Color.aniAccent : Color.aniCardBackground)
                        )
                        .foregroundColor(isOn ? .white : Color.aniPrimaryText)
                }
                .buttonStyle(.plain)
            }
        }
    }
}
