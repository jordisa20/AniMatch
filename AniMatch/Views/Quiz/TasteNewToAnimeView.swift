//
//  TasteNewToAnimeView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/5/25.
//

import SwiftUI

/// Flow for: "No, I'm new to anime"
/// Uses rounded chips (not tiny pills) and generates beginner-friendly recs,
/// then pushes TasteQuizResultsView.
struct TasteNewToAnimeView: View {
    @State private var showTypes: Set<String> = []
    @State private var storyTypes: Set<String> = []
    @State private var tones: Set<String> = []

    @State private var isLoading = false
    @State private var errorMessage: String? = nil

    @State private var recommendations: [Anime] = []
    @State private var showResults = false

    private let minSelections = 2

    var body: some View {
        ZStack {
            Color.aniBackground.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 24) {
                // HEADER
                VStack(alignment: .leading, spacing: 8) {
                    Text("Tell Us What You’re Into")
                        .font(.largeTitle.bold())
                        .foregroundColor(Color.aniPrimaryText)

                    Text("We’ll recommend beginner-friendly anime that match your vibe.")
                        .font(.subheadline)
                        .foregroundColor(Color.aniSecondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 16)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 24) {

                        // SECTION 1 – Shows normally watched
                        section(
                            title: "What kind of shows do you normally watch?",
                            subtitle: "Pick a few that match your usual taste.",
                            options: showTypeOptions,
                            selection: $showTypes
                        )

                        // SECTION 2 – Story vibe
                        section(
                            title: "What kind of story sounds most interesting right now?",
                            subtitle: nil,
                            options: storyTypeOptions,
                            selection: $storyTypes
                        )

                        // SECTION 3 – Tone
                        section(
                            title: "What tone are you in the mood for?",
                            subtitle: nil,
                            options: toneOptions,
                            selection: $tones,
                            maxPerRow: 2
                        )

                        if let error = errorMessage {
                            Text(error)
                                .font(.footnote)
                                .foregroundColor(.red)
                                .padding(.top, 4)
                        }

                        Spacer(minLength: 12)
                    }
                    .padding(.bottom, 16)
                }

                // BUTTON
                seeMatchesButton
            }
            .padding(.horizontal, 20)

            if isLoading {
                Color.black.opacity(0.2)
                    .ignoresSafeArea()
                ProgressView("Finding beginner-friendly picks…")
                    .padding()
                    .background(Color.aniCardBackground)
                    .cornerRadius(12)
                    .foregroundColor(Color.aniPrimaryText)
            }
        }
        // ✅ You can go back to the “Have you watched anime before?” screen
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showResults) {
            TasteQuizResultsView(recommendations: recommendations)
        }
    }

    // MARK: - Sections

    private func section(
        title: String,
        subtitle: String?,
        options: [String],
        selection: Binding<Set<String>>,
        maxPerRow: Int = 2
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundColor(Color.aniPrimaryText)

            if let subtitle = subtitle {
                Text(subtitle)
                    .font(.footnote)
                    .foregroundColor(Color.aniSecondaryText)
            }

            // chips
            FlexibleChipGrid(
                options: options,
                selection: selection,
                maxPerRow: maxPerRow
            )
        }
    }

    // MARK: - Button

    private var seeMatchesButton: some View {
        let totalSelected = showTypes.count + storyTypes.count + tones.count
        let disabled = totalSelected < minSelections || isLoading

        return VStack(spacing: 4) {
            Button {
                Task { await generateBeginnerRecommendations() }
            } label: {
                Text("See My Matches")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, minHeight: 55)
                    .background(disabled ? Color.aniAccent.opacity(0.3) : Color.aniAccent)
                    .cornerRadius(14)
            }
            .disabled(disabled)

            Text("\(totalSelected) of at least \(minSelections) selected")
                .font(.footnote)
                .foregroundColor(disabled ? .red : Color.aniSecondaryText)
        }
        .padding(.bottom, 16)
    }

    // MARK: - Data / Options

    private var showTypeOptions: [String] {
        [
            "Action / Superhero",
            "Romance / Drama",
            "Comedy / Sitcom",
            "Sci-Fi / Fantasy",
            "Mystery / Thriller",
            "Slice of Life / Chill",
            "Horror / Supernatural"
        ]
    }

    private var storyTypeOptions: [String] {
        [
            "Big adventure with a journey",
            "Character becoming stronger over time",
            "Cozy everyday life",
            "Emotional, dramatic story",
            "Romantic tension and relationships",
            "Dark mystery or psychological",
            "Exploring a sci-fi world"
        ]
    }

    private var toneOptions: [String] {
        [
            "Light & fun",
            "Balanced mix",
            "Dark & intense"
        ]
    }

    // MARK: - Recommendation Logic

    private func generateBeginnerRecommendations() async {
        guard !isLoading else { return }

        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }

        // Map chips → rough genre/theme sets for TasteProfile
        let genreSet = mapGenres(from: showTypes, storyTypes: storyTypes)
        let themeSet = mapThemes(from: storyTypes)
        let demoSet: Set<String> = []  // extend later if you add demographics

        // Update persistent profile
        let _ = TasteProfileStore.shared.applySelections(
            genres: genreSet,
            themes: themeSet,
            demographics: demoSet
        )

        // Use advanced recommendation engine
        let recommendations = await RecommendationEngine.generateRecommendations(
            selectedAnime: [],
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
        if !finalList.isEmpty {
            print("📊 Top 5 recommendations (as shown in app):")
            for (idx, anime) in finalList.prefix(5).enumerated() {
                print("   \(idx + 1). \(anime.title) - Genres: \(anime.genres?.joined(separator: ", ") ?? "none")")
            }
        }

        // Save quiz result to Firestore
        TasteQuizResultStore.shared.saveLastQuiz(
            selectedGenres: Array(genreSet),
            selectedThemes: Array(themeSet),
            selectedDemographics: Array(demoSet),
            likedAnimeTitles: [],
            recommendations: recommendations
        )

        await MainActor.run {
            self.recommendations = recommendations
            self.isLoading = false
            self.showResults = true
        }
    }

    private func mapGenres(from shows: Set<String>, storyTypes: Set<String>) -> Set<String> {
        var genres = Set<String>()

        // Show types → genres
        for s in shows {
            switch s {
            case "Action / Superhero":
                genres.formUnion(["Action", "Super Power", "Supernatural"])
            case "Romance / Drama":
                genres.formUnion(["Romance", "Drama"])
            case "Comedy / Sitcom":
                genres.formUnion(["Comedy"])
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

        // Story vibes → more genres
        for s in storyTypes {
            switch s {
            case "Big adventure with a journey":
                genres.formUnion(["Adventure", "Action"])
            case "Character becoming stronger over time":
                genres.formUnion(["Action", "Shounen"])
            case "Cozy everyday life":
                genres.formUnion(["Slice of Life", "Comedy"])
            case "Emotional, dramatic story":
                genres.formUnion(["Drama", "Romance"])
            case "Romantic tension and relationships":
                genres.formUnion(["Romance"])
            case "Dark mystery or psychological":
                genres.formUnion(["Mystery", "Psychological"])
            case "Exploring a sci-fi world":
                genres.formUnion(["Sci-Fi"])
            default:
                break
            }
        }
        return genres
    }

    private func mapThemes(from storyTypes: Set<String>) -> Set<String> {
        var themes = Set<String>()
        for s in storyTypes {
            switch s {
            case "Big adventure with a journey":
                themes.formUnion(["Adventure", "Journey"])
            case "Character becoming stronger over time":
                themes.formUnion(["Training", "Power Progression"])
            case "Cozy everyday life":
                themes.formUnion(["Iyashikei", "Slice of Life"])
            case "Emotional, dramatic story":
                themes.formUnion(["Tragedy"])
            case "Romantic tension and relationships":
                themes.formUnion(["Romance"])
            case "Dark mystery or psychological":
                themes.formUnion(["Psychological", "Mystery"])
            case "Exploring a sci-fi world":
                themes.formUnion(["Sci-Fi", "Future"])
            default:
                break
            }
        }
        return themes
    }
}

/// Rounded “chip” like your tropes quiz, not tiny pills.
private struct TasteChip: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.callout)
                .foregroundColor(isSelected ? .white : Color.aniPrimaryText)
                .padding(.vertical, 8)
                .padding(.horizontal, 14)
                .background(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(isSelected ? Color.aniAccent : Color.aniCardBackground)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(
                            isSelected ? Color.clear : Color.aniAccent.opacity(0.4),
                            lineWidth: 1
                        )
                )
        }
        .buttonStyle(.plain)
    }
}

/// Flexible grid that wraps chips across lines.
private struct FlexibleChipGrid: View {
    let options: [String]
    @Binding var selection: Set<String>
    var maxPerRow: Int = 2

    var body: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: maxPerRow),
            alignment: .leading,
            spacing: 8
        ) {
            ForEach(options, id: \.self) { option in
                let isSelected = selection.contains(option)
                TasteChip(label: option, isSelected: isSelected) {
                    if isSelected {
                        selection.remove(option)
                    } else {
                        selection.insert(option)
                    }
                }
            }
        }
    }
}
