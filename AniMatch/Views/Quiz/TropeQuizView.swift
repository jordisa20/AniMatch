//
//  TropeQuizView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/4/25.
//

import SwiftUI

// MARK: - Main Trope Quiz View

struct TropeQuizView: View {

    // MARK: - UI State
    @State private var query: String = ""
    @State private var selected: [Trope] = []
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil

    // Recommendations from Jikan
    @State private var recommendations: [Anime] = []
    @State private var showResults: Bool = false

    private let maxSelection = 5
    private let sections: [TropeSection] = TropeSection.sampleData()

    var body: some View {
        ZStack {
            Color.aniBackground.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 20) {

                // MARK: Header
                VStack(spacing: 6) {
                    Text("Find Your Next Anime")
                        .font(.largeTitle.bold())
                        .foregroundColor(Color.aniPrimaryText)

                    Text("Pick up to 5 tropes you enjoy.")
                        .font(.subheadline)
                        .foregroundColor(Color.aniSecondaryText)
                }
                .padding(.top, 8)

                // MARK: Search Bar
                searchBar

                // MARK: Selected Tropes Row
                if !selected.isEmpty {
                    selectedRow
                }

                // MARK: Trope Sections
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 28) {
                        ForEach(sections) { section in
                            tropeSection(section)
                        }
                    }
                    .padding(.bottom, 100)
                }

                Spacer()

                // MARK: Continue Button
                continueButton

                // Error text (if any)
                if let error = errorMessage {
                    Text(error)
                        .font(.footnote)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)
                }
            }
            .padding(.horizontal, 20)

            if isLoading {
                // Simple overlay while finding recs
                Color.black.opacity(0.2)
                    .ignoresSafeArea()
                ProgressView("Finding anime for your tropes…")
                    .padding()
                    .background(Color.aniCardBackground)
                    .cornerRadius(12)
                    .foregroundColor(Color.aniPrimaryText)
            }
        }
        .navigationBarBackButtonHidden()
        .navigationDestination(isPresented: $showResults) {
            TropeQuizResultsView(recommendations: recommendations)
        }
    }
}

// ============================================================================
// MARK: - Search Bar
// ============================================================================

extension TropeQuizView {

    private var searchBar: some View {
        HStack {
            TextField("Search tropes…", text: $query)
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
                .padding(12)
                .background(Color.aniCardBackground)
                .cornerRadius(12)

            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .foregroundColor(Color.aniSecondaryText)
                }
            }
        }
    }
}

// ============================================================================
// MARK: - Selected Tropes Preview Chips
// ============================================================================

extension TropeQuizView {

    private var selectedRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(selected) { trope in
                    HStack(spacing: 6) {
                        Text(trope.emoji)
                        Text(trope.name)
                            .font(.caption)
                        Button {
                            removeTrope(trope)
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.white.opacity(0.9))
                                .font(.caption)
                        }
                    }
                    .padding(.vertical, 6)
                    .padding(.horizontal, 10)
                    .background(Color.aniAccent)
                    .cornerRadius(12)
                }
            }
            .padding(.vertical, 4)
        }
    }
}

// ============================================================================
// MARK: - Trope Sections
// ============================================================================

extension TropeQuizView {

    private func tropeSection(_ section: TropeSection) -> some View {
        VStack(alignment: .leading, spacing: 12) {

            Text(section.title)
                .font(.headline.bold())
                .foregroundColor(Color.aniPrimaryText)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())],
                      spacing: 14) {

                ForEach(filteredTropes(section.tropes)) { trope in
                    tropeChip(trope)
                }
            }
        }
    }

    private func filteredTropes(_ tropes: [Trope]) -> [Trope] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return tropes }

        return tropes.filter { trope in
            trope.name.lowercased().contains(trimmed.lowercased())
        }
    }
}

// ============================================================================
// MARK: - Trope Chip UI
// ============================================================================

extension TropeQuizView {

    private func tropeChip(_ trope: Trope) -> some View {

        let isSelected = selected.contains(where: { $0.id == trope.id })
        let isDisabled = !isSelected && selected.count >= maxSelection

        return Button {
            if isSelected {
                removeTrope(trope)
            } else if selected.count < maxSelection {
                addTrope(trope)
            }
        } label: {
            HStack(spacing: 6) {
                Text(trope.emoji)
                Text(trope.name)
                    .lineLimit(1)
                    .font(.callout)
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity)
            .background(
                isSelected ? Color.aniAccent : Color.aniCardBackground
            )
            .foregroundColor(isSelected ? .white : Color.aniPrimaryText)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        isSelected ? Color.clear : Color.aniAccent.opacity(0.5),
                        lineWidth: 1
                    )
            )
            .cornerRadius(12)
            .opacity(isDisabled ? 0.4 : 1.0)
            .scaleEffect(isSelected ? 1.03 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: selected)
        }
        .disabled(isDisabled)
    }
}

// ============================================================================
// MARK: - Continue Button + Recommendation Logic
// ============================================================================

extension TropeQuizView {

    private var continueButton: some View {
        Button {
            Task {
                await generateRecommendations()
            }
        } label: {
            Text(buttonTitle)
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, minHeight: 55)
                .background(
                    (selected.isEmpty || isLoading)
                    ? Color.aniAccent.opacity(0.3)
                    : Color.aniAccent
                )
                .cornerRadius(14)
                .padding(.bottom, 16)
        }
        .disabled(selected.isEmpty || isLoading)
    }

    private var buttonTitle: String {
        if isLoading {
            return "Finding anime..."
        } else if selected.isEmpty {
            return "Select at least 1 trope"
        } else {
            return "Generate Recommendations"
        }
    }

    // MARK: - Core: Generate Recommendations from Tropes

    private func generateRecommendations() async {
        guard !selected.isEmpty, !isLoading else { return }

        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }

        // 1) Build combined keyword set from selected tropes
        let keywords = buildKeywords(from: selected)
        let queryString = keywords.joined(separator: " ")

        do {
            // 2) Search Jikan using combined keywords
            let response = try await JikanService.shared.searchAnime(query: queryString)

            // 3) Map into your Anime model
            let mapped = response.data.map { Anime.fromJikan($0) }

            // 4) Score by genre overlap vs trope keywords (simple heuristic)
            let keySet = Set(keywords.map { $0.lowercased() })

            let scored: [(Anime, Int)] = mapped.map { anime in
                let genreStrings = (anime.genres ?? []).map { $0.lowercased() }
                let hits = genreStrings.filter { keySet.contains($0) }.count
                return (anime, hits)
            }

            // 5) Sort best matches first, drop total mismatches, limit to top 20
            let ranked = scored
                .sorted { lhs, rhs in
                    if lhs.1 == rhs.1 {
                        return lhs.0.title < rhs.0.title  // tie-breaker: title
                    }
                    return lhs.1 > rhs.1
                }
                .filter { $0.1 > 0 }

            let top = ranked.prefix(20).map { $0.0 }

            await MainActor.run {
                self.recommendations = top.isEmpty ? mapped.prefix(20).map { $0 } : top
                self.isLoading = false
                self.showResults = true
            }

        } catch {
            await MainActor.run {
                self.errorMessage = "Couldn't fetch anime for those tropes. Try different picks."
                self.isLoading = false
            }
        }
    }

    // Extract and normalize keywords for search/scoring
    private func buildKeywords(from tropes: [Trope]) -> [String] {
        let all = tropes.flatMap { $0.keywords }
        return Array(Set(all)) // unique
    }

    private func addTrope(_ trope: Trope) {
        selected.append(trope)
    }

    private func removeTrope(_ trope: Trope) {
        selected.removeAll(where: { $0.id == trope.id })
    }
}

// ============================================================================
// MARK: - Results Screen
// ============================================================================

struct TropeQuizResultsView: View {
    let recommendations: [Anime]

    @Environment(\.dismiss) private var dismiss
    @State private var selectedAnime: Anime? = nil

    var body: some View {
        ZStack {
            Color.aniBackground.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 24) {

                Text("Your Recommendations")
                    .font(.title.bold())
                    .foregroundColor(Color.aniPrimaryText)

                if recommendations.isEmpty {
                    VStack(spacing: 10) {
                        Text("No matches found")
                            .font(.headline)
                            .foregroundColor(Color.aniPrimaryText)
                        Text("Try different trope combinations to get new results.")
                            .font(.subheadline)
                            .foregroundColor(Color.aniSecondaryText)
                    }
                    .padding(.top, 40)
                    Spacer()
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 20) {
                            ForEach(recommendations) { anime in
                                AnimeCard(anime: anime) {
                                    selectedAnime = anime
                                }
                            }
                        }
                        .padding(.horizontal, 4)
                    }

                    Spacer()

                    Button {
                        dismiss()
                    } label: {
                        Text("Retake Trope Quiz")
                            .font(.system(size: 18, weight: .semibold))
                            .frame(maxWidth: .infinity, minHeight: 50)
                            .foregroundColor(.white)
                            .background(Color.aniAccent)
                            .cornerRadius(12)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
        }
        .navigationDestination(item: $selectedAnime) { anime in
            AnimeDetailView(
                anime: anime,
                origin: .quizResults,
                currentStep: .constant(5)
            )
        }
    }
}

// ============================================================================
// MARK: - Data Models (UI-only Tropes)
// ============================================================================

struct Trope: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let emoji: String
    let keywords: [String]   // used for search + Jikan scoring
}

struct TropeSection: Identifiable {
    let id = UUID()
    let title: String
    let tropes: [Trope]

    static func sampleData() -> [TropeSection] {
        return [
            TropeSection(
                title: "Action & Strategy",
                tropes: [
                    Trope(
                        name: "Overpowered MC",
                        emoji: "💪",
                        keywords: ["action", "fantasy", "supernatural", "shounen"]
                    ),
                    Trope(
                        name: "Underdog Hero",
                        emoji: "🐺",
                        keywords: ["action", "drama", "sports", "shounen"]
                    ),
                    Trope(
                        name: "Antihero",
                        emoji: "🖤",
                        keywords: ["psychological", "drama", "thriller", "seinen"]
                    ),
                    Trope(
                        name: "Brilliant Strategist",
                        emoji: "🧠",
                        keywords: ["psychological", "mystery", "thriller"]
                    ),
                    Trope(
                        name: "Tournament Arc",
                        emoji: "🏆",
                        keywords: ["action", "sports", "shounen"]
                    )
                ]
            ),
            TropeSection(
                title: "Fantasy & Sci-Fi",
                tropes: [
                    Trope(
                        name: "Isekai / Reincarnation",
                        emoji: "🔁",
                        keywords: ["isekai", "fantasy", "adventure"]
                    ),
                    Trope(
                        name: "Fantasy Adventure Party",
                        emoji: "✨",
                        keywords: ["fantasy", "adventure"]
                    ),
                    Trope(
                        name: "Magic School / Academy",
                        emoji: "🎓",
                        keywords: ["fantasy", "magic", "school"]
                    ),
                    Trope(
                        name: "Time Travel / Paradox",
                        emoji: "⏳",
                        keywords: ["sci-fi", "time travel", "psychological"]
                    )
                ]
            ),
            TropeSection(
                title: "Mystery & Thriller",
                tropes: [
                    Trope(
                        name: "Dark Psychological",
                        emoji: "🧩",
                        keywords: ["psychological", "drama", "thriller"]
                    ),
                    Trope(
                        name: "Mystery & Investigation",
                        emoji: "🕵️",
                        keywords: ["mystery", "detective", "thriller"]
                    ),
                    Trope(
                        name: "Survival / Death Game",
                        emoji: "☠️",
                        keywords: ["horror", "survival", "psychological"]
                    )
                ]
            ),
            TropeSection(
                title: "Romance",
                tropes: [
                    Trope(
                        name: "Enemies to Lovers",
                        emoji: "🔥",
                        keywords: ["romance", "drama"]
                    ),
                    Trope(
                        name: "Friends to Lovers",
                        emoji: "💕",
                        keywords: ["romance", "slice of life"]
                    ),
                    Trope(
                        name: "Slow-Burn Romance",
                        emoji: "🕯️",
                        keywords: ["romance", "drama", "slice of life"]
                    )
                ]
            ),
            TropeSection(
                title: "Vibe",
                tropes: [
                    Trope(
                        name: "Chaotic Comedy",
                        emoji: "🤪",
                        keywords: ["comedy", "parody"]
                    ),
                    Trope(
                        name: "Cozy Slice of Life",
                        emoji: "☕️",
                        keywords: ["slice of life", "comedy"]
                    ),
                    Trope(
                        name: "Emotional Tearjerker",
                        emoji: "😭",
                        keywords: ["drama", "romance", "tragedy"]
                    )
                ]
            )
        ]
    }
}

#Preview {
    NavigationStack {
        TropeQuizView()
    }
}
