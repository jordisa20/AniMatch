//
//  TasteQuizView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/5/25.
//

import SwiftUI

struct TasteQuizView: View {

    // MARK: - Flow State

    private enum Audience {
        case unknown
        case experienced
        case beginner
    }

    private enum Step {
        case welcome
        case pickAnime               // experienced only
        case recMode                 // experienced only
        case vibe                    // experienced only
        case beginnerShows           // beginner only
        case beginnerStory           // beginner only
        case beginnerTone            // beginner only
        case summary
    }

    private enum RecommendationMode: String {
        case familiar
        case expand
        case explore
    }

    @State private var audience: Audience = .unknown
    @State private var step: Step = .welcome

    // MARK: - Shared Quiz State

    @State private var recommendationMode: RecommendationMode? = nil

    // vibe / mood
    @State private var tonightVibe: String? = nil
    @State private var pacingPreference: String? = nil

    // MARK: - Experienced User State

    @State private var likedAnime: [Anime] = []
    @State private var animeSearchQuery: String = ""
    @State private var animeSearchResults: [Anime] = []
    @State private var isSearchingAnime: Bool = false
    @State private var animeSearchError: String? = nil

    private let maxLikedAnime = 5

    // MARK: - Beginner User State

    @State private var realWorldShowTypes: Set<String> = []
    @State private var storyVibes: Set<String> = []
    @State private var toneChoices: Set<String> = []

    // MARK: - Recommendation / Navigation State

    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    @State private var recommendations: [Anime] = []
    @State private var showResults: Bool = false

    // MARK: - Vibe Options

    private let tonightVibeOptions: [String] = [
        "High action fights",
        "Emotional journey",
        "Dark and intense",
        "Light and funny",
        "Romance-focused",
        "Sci-fi mystery adventure"
    ]

    private let pacingOptions: [String] = [
        "Fast-paced",
        "Balanced",
        "Slow burn"
    ]

    // Beginner options (non-anime show types)
    private let realWorldOptions: [String] = [
        "Action / Superhero",
        "Romance / Drama",
        "Comedy",
        "Sci-fi / Fantasy",
        "Mystery / Thriller",
        "Slice of life / Chill",
        "Horror"
    ]

    private let storyVibeOptions: [String] = [
        "Big adventure",
        "Character getting stronger",
        "Cute everyday life",
        "Emotional / tearjerker",
        "Romance with tension",
        "Dark mystery",
        "Exploring a cool world"
    ]

    private let toneOptions: [String] = [
        "Light + fun",
        "Balanced",
        "Dark + heavy",
        "Thoughtful / slow",
        "Adrenaline rush"
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                Color.aniBackground.ignoresSafeArea()

                VStack(alignment: .leading, spacing: 24) {
                    contentForCurrentStep

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 8)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)

                if isLoading {
                    Color.black.opacity(0.25)
                        .ignoresSafeArea()
                    ProgressView("Finding anime for your taste…")
                        .padding()
                        .background(Color.aniCardBackground)
                        .cornerRadius(14)
                        .foregroundColor(Color.aniPrimaryText)
                }
            }
            .navigationTitle("Anime Match Quiz")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(isPresented: $showResults) {
                TasteQuizResultsView(recommendations: recommendations)
            }
        }
    }

    // MARK: - Step Router

    @ViewBuilder
    private var contentForCurrentStep: some View {
        switch step {
        case .welcome:
            welcomeStep

        case .pickAnime:
            experiencedPickAnimeStep

        case .recMode:
            recModeStep

        case .vibe:
            vibeStep

        case .beginnerShows:
            beginnerShowsStep

        case .beginnerStory:
            beginnerStoryStep

        case .beginnerTone:
            beginnerToneStep

        case .summary:
            summaryStep
        }
    }
}

// MARK: - Step: Welcome

extension TasteQuizView {
    private var welcomeStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Let’s find your next anime.")
                .font(.largeTitle.bold())
                .foregroundColor(Color.aniPrimaryText)

            Text("First, tell us where you’re starting from.")
                .font(.subheadline)
                .foregroundColor(Color.aniSecondaryText)

            Spacer().frame(height: 8)

            VStack(spacing: 12) {
                Button {
                    audience = .experienced
                    step = .pickAnime
                    errorMessage = nil
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("I’ve watched anime before")
                                .font(.headline)
                            Text("Recommend new shows based on what I already like.")
                                .font(.subheadline)
                                .foregroundColor(Color.aniSecondaryText)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(Color.aniSecondaryText)
                    }
                    .padding()
                    .background(Color.aniCardBackground)
                    .cornerRadius(16)
                }

                Button {
                    audience = .beginner
                    step = .beginnerShows
                    errorMessage = nil
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("I’m new to anime")
                                .font(.headline)
                            Text("Match anime to the kind of shows I already enjoy.")
                                .font(.subheadline)
                                .foregroundColor(Color.aniSecondaryText)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(Color.aniSecondaryText)
                    }
                    .padding()
                    .background(Color.aniCardBackground)
                    .cornerRadius(16)
                }
            }

            Spacer()
        }
    }
}

// MARK: - Step: Experienced – Pick Anime

extension TasteQuizView {
    private var experiencedPickAnimeStep: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Pick a few anime you like")
                .font(.title2.bold())
                .foregroundColor(Color.aniPrimaryText)

            Text("Search and add up to \(maxLikedAnime) series you enjoyed. This teaches AniMatch your taste.")
                .font(.subheadline)
                .foregroundColor(Color.aniSecondaryText)

            // Selected row
            if !likedAnime.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(likedAnime) { anime in
                            HStack(spacing: 6) {
                                Text(anime.title)
                                    .font(.caption)
                                    .lineLimit(1)
                                Button {
                                    likedAnime.removeAll { $0.id == anime.id }
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.caption)
                                }
                            }
                            .padding(.vertical, 6)
                            .padding(.horizontal, 10)
                            .background(Color.aniAccent)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }

            // Search bar
            HStack {
                TextField("Search anime by name…", text: $animeSearchQuery)
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)
                    .padding(10)
                    .background(Color.aniCardBackground)
                    .cornerRadius(12)

                Button {
                    Task { await searchAnime() }
                } label: {
                    if isSearchingAnime {
                        ProgressView()
                            .tint(Color.aniAccent)
                    } else {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(Color.aniAccent)
                    }
                }
                .disabled(animeSearchQuery.trimmingCharacters(in: .whitespaces).isEmpty || isSearchingAnime)
            }

            if let animeSearchError {
                Text(animeSearchError)
                    .font(.footnote)
                    .foregroundColor(.red)
            }

            // Search results
            if !animeSearchResults.isEmpty {
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(animeSearchResults) { anime in
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(anime.title)
                                        .font(.subheadline)
                                        .foregroundColor(Color.aniPrimaryText)
                                    if let genres = anime.genres, !genres.isEmpty {
                                        Text(genres.joined(separator: " · "))
                                            .font(.caption)
                                            .foregroundColor(Color.aniSecondaryText)
                                            .lineLimit(1)
                                    }
                                }
                                Spacer()
                                let alreadySelected = likedAnime.contains(where: { $0.id == anime.id })
                                Button(alreadySelected ? "Added" : "Add") {
                                    if !alreadySelected && likedAnime.count < maxLikedAnime {
                                        likedAnime.append(anime)
                                    }
                                }
                                .font(.caption)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(alreadySelected ? Color.aniSecondaryText.opacity(0.4) : Color.aniAccent)
                                .foregroundColor(.white)
                                .cornerRadius(999)
                                .disabled(alreadySelected || likedAnime.count >= maxLikedAnime)
                            }
                            .padding(10)
                            .background(Color.aniCardBackground)
                            .cornerRadius(10)
                        }
                    }
                }
            }

            Spacer()

            Button {
                if likedAnime.isEmpty {
                    errorMessage = "Pick at least one anime you like so AniMatch knows your taste."
                } else {
                    errorMessage = nil
                    step = .recMode
                }
            } label: {
                Text("Continue")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .foregroundColor(.white)
                    .background(likedAnime.isEmpty ? Color.aniAccent.opacity(0.4) : Color.aniAccent)
                    .cornerRadius(14)
            }
            .disabled(likedAnime.isEmpty)
        }
    }

    private func searchAnime() async {
        let trimmed = animeSearchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        await MainActor.run {
            isSearchingAnime = true
            animeSearchError = nil
        }

        do {
            let response: JikanAnimeResponse = try await JikanService.shared.searchAnime(query: trimmed)
            let mapped = response.data.map { Anime.fromJikan($0) }

            await MainActor.run {
                self.animeSearchResults = mapped
                self.isSearchingAnime = false
            }
        } catch {
            await MainActor.run {
                self.animeSearchError = "Couldn’t search right now. Please try again."
                self.isSearchingAnime = false
            }
        }
    }
}

// MARK: - Step: Experienced – Recommendation Mode

extension TasteQuizView {
    private var recModeStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("What kind of recommendations do you want?")
                .font(.title2.bold())
                .foregroundColor(Color.aniPrimaryText)

            Text("We’ll start from the anime you picked and then either stay close, gently expand, or push you outside your comfort zone.")
                .font(.subheadline)
                .foregroundColor(Color.aniSecondaryText)

            VStack(spacing: 12) {
                recModeButton(
                    mode: .familiar,
                    title: "Keep it familiar",
                    subtitle: "Stay close to the shows you already love."
                )
                recModeButton(
                    mode: .expand,
                    title: "Similar but new",
                    subtitle: "Same vibe, but different genres and twists."
                )
                recModeButton(
                    mode: .explore,
                    title: "Outside my comfort zone",
                    subtitle: "Things you probably wouldn’t click yourself, but still fit pieces of your taste."
                )
            }

            Spacer()

            Button {
                if recommendationMode == nil {
                    errorMessage = "Pick one of the options above to continue."
                } else {
                    errorMessage = nil
                    step = .vibe
                }
            } label: {
                Text("Continue")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .foregroundColor(.white)
                    .background(recommendationMode == nil ? Color.aniAccent.opacity(0.4) : Color.aniAccent)
                    .cornerRadius(14)
            }
            .disabled(recommendationMode == nil)
        }
    }

    private func recModeButton(mode: RecommendationMode, title: String, subtitle: String) -> some View {
        let isSelected = recommendationMode == mode

        return Button {
            recommendationMode = mode
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundColor(Color.aniSecondaryText)
                }
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(Color.aniAccent)
                }
            }
            .padding()
            .background(Color.aniCardBackground)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color.aniAccent : Color.clear, lineWidth: 2)
            )
            .cornerRadius(16)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Step: Experienced – Vibe & Pacing

extension TasteQuizView {
    private var vibeStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("What are you in the mood for tonight?")
                .font(.title2.bold())
                .foregroundColor(Color.aniPrimaryText)

            // Tonight vibe
            VStack(alignment: .leading, spacing: 8) {
                Text("Pick the vibe")
                    .font(.headline)
                    .foregroundColor(Color.aniPrimaryText)

                FlowChipGrid(
                    options: tonightVibeOptions,
                    selected: Binding(
                        get: { tonightVibe.map { Set([$0]) } ?? [] },
                        set: { newSet in
                            tonightVibe = newSet.first
                        }
                    )
                )
            }

            // Pacing
            VStack(alignment: .leading, spacing: 8) {
                Text("And the pacing?")
                    .font(.headline)
                    .foregroundColor(Color.aniPrimaryText)

                FlowChipGrid(
                    options: pacingOptions,
                    selected: Binding(
                        get: { pacingPreference.map { Set([$0]) } ?? [] },
                        set: { newSet in
                            pacingPreference = newSet.first
                        }
                    )
                )
            }

            Spacer()

            Button {
                if tonightVibe == nil {
                    errorMessage = "Pick at least a vibe so AniMatch knows what you feel like watching."
                } else {
                    errorMessage = nil
                    step = .summary
                }
            } label: {
                Text("Continue")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .foregroundColor(.white)
                    .background(tonightVibe == nil ? Color.aniAccent.opacity(0.4) : Color.aniAccent)
                    .cornerRadius(14)
            }
            .disabled(tonightVibe == nil)
        }
    }
}

// MARK: - Beginner Flow

extension TasteQuizView {
    private var beginnerShowsStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("What kind of shows do you normally watch?")
                .font(.title2.bold())
                .foregroundColor(Color.aniPrimaryText)

            Text("This helps us map your existing taste into anime.")
                .font(.subheadline)
                .foregroundColor(Color.aniSecondaryText)

            FlowChipGrid(
                options: realWorldOptions,
                selected: $realWorldShowTypes
            )

            Spacer()

            Button {
                if realWorldShowTypes.isEmpty {
                    errorMessage = "Pick at least one type of show you usually enjoy."
                } else {
                    errorMessage = nil
                    step = .beginnerStory
                }
            } label: {
                Text("Continue")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .foregroundColor(.white)
                    .background(realWorldShowTypes.isEmpty ? Color.aniAccent.opacity(0.4) : Color.aniAccent)
                    .cornerRadius(14)
            }
            .disabled(realWorldShowTypes.isEmpty)
        }
    }

    private var beginnerStoryStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("What kind of story sounds fun right now?")
                .font(.title2.bold())
                .foregroundColor(Color.aniPrimaryText)

            FlowChipGrid(
                options: storyVibeOptions,
                selected: $storyVibes
            )

            Spacer()

            Button {
                if storyVibes.isEmpty {
                    errorMessage = "Pick at least one story vibe."
                } else {
                    errorMessage = nil
                    step = .beginnerTone
                }
            } label: {
                Text("Continue")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .foregroundColor(.white)
                    .background(storyVibes.isEmpty ? Color.aniAccent.opacity(0.4) : Color.aniAccent)
                    .cornerRadius(14)
            }
            .disabled(storyVibes.isEmpty)
        }
    }

    private var beginnerToneStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("What tone do you want the anime to have?")
                .font(.title2.bold())
                .foregroundColor(Color.aniPrimaryText)

            FlowChipGrid(
                options: toneOptions,
                selected: $toneChoices
            )

            Spacer()

            Button {
                if toneChoices.isEmpty {
                    errorMessage = "Pick at least one tone."
                } else {
                    errorMessage = nil
                    step = .summary
                }
            } label: {
                Text("Continue")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .foregroundColor(.white)
                    .background(toneChoices.isEmpty ? Color.aniAccent.opacity(0.4) : Color.aniAccent)
                    .cornerRadius(14)
            }
            .disabled(toneChoices.isEmpty)
        }
    }
}

// MARK: - Summary + Generate Recommendations

extension TasteQuizView {
    private var summaryStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Review your picks")
                .font(.title2.bold())
                .foregroundColor(Color.aniPrimaryText)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    if audience == .experienced {
                        if !likedAnime.isEmpty {
                            summarySection(title: "Anime you like", items: likedAnime.map { $0.title })
                        }
                        if let recommendationMode {
                            summarySection(title: "Recommendation style", items: [modeLabel(for: recommendationMode)])
                        }
                        if let tonightVibe {
                            summarySection(title: "Tonight’s vibe", items: [tonightVibe])
                        }
                        if let pacingPreference {
                            summarySection(title: "Pacing", items: [pacingPreference])
                        }
                    } else if audience == .beginner {
                        if !realWorldShowTypes.isEmpty {
                            summarySection(title: "Shows you normally watch", items: Array(realWorldShowTypes))
                        }
                        if !storyVibes.isEmpty {
                            summarySection(title: "Story vibes you picked", items: Array(storyVibes))
                        }
                        if !toneChoices.isEmpty {
                            summarySection(title: "Tone", items: Array(toneChoices))
                        }
                    }
                }
            }

            Spacer()

            Button {
                Task {
                    await generateRecommendations()
                }
            } label: {
                Text("See My Matches")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .foregroundColor(.white)
                    .background(Color.aniAccent)
                    .cornerRadius(14)
            }
        }
    }

    private func summarySection(title: String, items: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(Color.aniPrimaryText)

            if items.isEmpty {
                Text("None")
                    .font(.caption)
                    .foregroundColor(Color.aniSecondaryText)
            } else {
                FlowChipGrid(
                    options: items,
                    selected: .constant(Set(items)) // read-only
                )
            }
        }
    }

    private func modeLabel(for mode: RecommendationMode) -> String {
        switch mode {
        case .familiar: return "Keep it familiar"
        case .expand:   return "Similar but new"
        case .explore:  return "Outside my comfort zone"
        }
    }

    // MARK: - Core Recommendation Logic

    private func generateRecommendations() async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }

        // 1) Build pseudo-genre/theme signals from answers

        var genreSignals = Set<String>()
        var themeSignals = Set<String>()
        var demoSignals = Set<String>()  // not heavily used yet

        // From experienced anime picks
        if audience == .experienced {
            let animeGenres = likedAnime.flatMap { $0.genres ?? [] }
            let animeThemes = likedAnime.flatMap { $0.themes ?? [] }
            genreSignals.formUnion(animeGenres)
            themeSignals.formUnion(animeThemes)

            if let tonightVibe {
                mapVibeToSignals(vibe: tonightVibe, genres: &genreSignals, themes: &themeSignals)
            }
            if let pacingPreference {
                mapPacingToSignals(pacing: pacingPreference, genres: &genreSignals, themes: &themeSignals)
            }
        }

        // From beginner answers
        if audience == .beginner {
            for type in realWorldShowTypes {
                mapRealWorldTypeToSignals(type: type, genres: &genreSignals, themes: &themeSignals)
            }
            for vibe in storyVibes {
                mapStoryVibeToSignals(vibe: vibe, genres: &genreSignals, themes: &themeSignals)
            }
            for tone in toneChoices {
                mapToneToSignals(tone: tone, genres: &genreSignals, themes: &themeSignals)
            }
        }

        // 2) Apply to TasteProfile
        let profile = TasteProfileStore.shared.applySelections(
            genres: genreSignals,
            themes: themeSignals,
            demographics: demoSignals
        )

        // 3) Build search keywords from updated profile
        var keywords = profile.topKeywords(limit: 6)

        // Add some freshest quiz-specific signals too
        keywords.append(contentsOf: Array(genreSignals.prefix(4)))
        keywords.append(contentsOf: Array(themeSignals.prefix(4)))

        // De-duplicate
        keywords = Array(Set(keywords))

        guard !keywords.isEmpty else {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = "We couldn’t derive a strong taste signal. Try picking a bit more next time."
            }
            return
        }

        do {
            // 4) Call Jikan search using combined keywords
            let jikanResults = try await JikanService.shared.searchAnime(keywords: keywords)
            var mapped = jikanResults.map { Anime.fromJikan($0) }

            // 5) Rank using TasteProfile
            mapped.sort { lhs, rhs in
                let s0 = profile.score(for: lhs)
                let s1 = profile.score(for: rhs)

                switch recommendationMode ?? .familiar {
                case .familiar:
                    // Highest score first
                    return s0 > s1
                case .expand:
                    // Prefer still-good matches but with some novelty
                    let novelty0 = noveltyScore(for: lhs, baseGenres: genreSignals)
                    let novelty1 = noveltyScore(for: rhs, baseGenres: genreSignals)
                    if abs(s0 - s1) < 0.1 {
                        return novelty0 > novelty1
                    }
                    return s0 > s1
                case .explore:
                    // Prefer slightly lower-score but still non-zero (soft explore)
                    let adjusted0 = s0 == 0 ? -100.0 : -abs(s0 - 1.0)
                    let adjusted1 = s1 == 0 ? -100.0 : -abs(s1 - 1.0)
                    return adjusted0 > adjusted1
                }
            }

            // Keep top 30
            let top = Array(mapped.prefix(30))

            // 6) Save latest quiz to Firestore if possible
            let likedTitles = likedAnime.map { $0.title }
            TasteQuizResultStore.shared.saveLastQuiz(
                selectedGenres: Array(genreSignals),
                selectedThemes: Array(themeSignals),
                selectedDemographics: Array(demoSignals),
                likedAnimeTitles: likedTitles,
                recommendations: top
            )

            await MainActor.run {
                self.recommendations = top
                self.isLoading = false
                self.showResults = true
            }
        } catch {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = "We couldn’t fetch recommendations right now. Please try again."
                print("TasteQuizView generateRecommendations error:", error)
            }
        }
    }

    // Novelty score: how many genres are *not* in the base
    private func noveltyScore(for anime: Anime, baseGenres: Set<String>) -> Double {
        guard let genres = anime.genres, !genres.isEmpty else { return 0 }
        let unique = genres.filter { !baseGenres.contains($0) }
        return Double(unique.count)
    }

    // MARK: - Mapping Helpers (vibes → genre/theme words)

    private func mapVibeToSignals(
        vibe: String,
        genres: inout Set<String>,
        themes: inout Set<String>
    ) {
        switch vibe {
        case "High action fights":
            genres.formUnion(["Action", "Adventure"])
            themes.formUnion(["Super Power"])
        case "Emotional journey":
            genres.formUnion(["Drama"])
            themes.formUnion(["Tragedy"])
        case "Dark and intense":
            genres.formUnion(["Horror", "Psychological"])
            themes.formUnion(["Survival"])
        case "Light and funny":
            genres.formUnion(["Comedy", "Slice of Life"])
        case "Romance-focused":
            genres.formUnion(["Romance", "Drama"])
        case "Sci-fi mystery adventure":
            genres.formUnion(["Sci-Fi", "Mystery"])
        default:
            break
        }
    }

    private func mapPacingToSignals(
        pacing: String,
        genres: inout Set<String>,
        themes: inout Set<String>
    ) {
        switch pacing {
        case "Fast-paced":
            themes.formUnion(["Battle", "Tournament"])
        case "Balanced":
            break
        case "Slow burn":
            themes.formUnion(["Psychological"])
        default:
            break
        }
    }

    private func mapRealWorldTypeToSignals(
        type: String,
        genres: inout Set<String>,
        themes: inout Set<String>
    ) {
        switch type {
        case "Action / Superhero":
            genres.formUnion(["Action", "Adventure"])
        case "Romance / Drama":
            genres.formUnion(["Romance", "Drama"])
        case "Comedy":
            genres.formUnion(["Comedy"])
        case "Sci-fi / Fantasy":
            genres.formUnion(["Sci-Fi", "Fantasy"])
        case "Mystery / Thriller":
            genres.formUnion(["Mystery", "Suspense"])
        case "Slice of life / Chill":
            genres.formUnion(["Slice of Life"])
        case "Horror":
            genres.formUnion(["Horror"])
        default:
            break
        }
    }

    private func mapStoryVibeToSignals(
        vibe: String,
        genres: inout Set<String>,
        themes: inout Set<String>
    ) {
        switch vibe {
        case "Big adventure":
            genres.formUnion(["Adventure", "Fantasy"])
        case "Character getting stronger":
            themes.formUnion(["Training", "Super Power"])
        case "Cute everyday life":
            genres.formUnion(["Slice of Life", "Comedy"])
        case "Emotional / tearjerker":
            genres.formUnion(["Drama"])
            themes.formUnion(["Tragedy"])
        case "Romance with tension":
            genres.formUnion(["Romance"])
        case "Dark mystery":
            genres.formUnion(["Mystery", "Psychological"])
        case "Exploring a cool world":
            genres.formUnion(["Fantasy", "Sci-Fi"])
        default:
            break
        }
    }

    private func mapToneToSignals(
        tone: String,
        genres: inout Set<String>,
        themes: inout Set<String>
    ) {
        switch tone {
        case "Light + fun":
            genres.formUnion(["Comedy", "Slice of Life"])
        case "Balanced":
            break
        case "Dark + heavy":
            genres.formUnion(["Horror", "Psychological"])
        case "Thoughtful / slow":
            themes.formUnion(["Psychological"])
        case "Adrenaline rush":
            genres.formUnion(["Action"])
        default:
            break
        }
    }
}

// MARK: - Shared Chip Grid View

/// Re-usable chip layout that feels like tags, not filters.
private struct FlowChipGrid: View {
    let options: [String]
    @Binding var selected: Set<String>

    // read-only mode: if binding is constant
    private var isReadOnly: Bool {
        // hacky but works: constant Set has no setter, but we don't rely on that here
        false
    }

    private let columns = [
        GridItem(.adaptive(minimum: 120), spacing: 8)
    ]

    var body: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 8) {
            ForEach(options, id: \.self) { option in
                let isOn = selected.contains(option)
                Button {
                    if selected.contains(option) {
                        selected.remove(option)
                    } else {
                        selected.insert(option)
                    }
                } label: {
                    Text(option)
                        .font(.system(size: 13, weight: .medium))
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
