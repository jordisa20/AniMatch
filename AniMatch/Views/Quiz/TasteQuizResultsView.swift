//
//  TasteQuizResultsView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/5/25.
//

import SwiftUI

struct TasteQuizResultsView: View {
    let recommendations: [Anime]

    @State private var selectedAnime: Anime? = nil
    @State private var sortOption: SortOption = .bestMatch

    // Use current profile (which should reflect the latest quiz selection)
    private let profile: TasteProfile = TasteProfileStore.shared.currentProfile()

    enum SortOption: String, CaseIterable, Identifiable {
        case bestMatch = "Best Match"
        case popular = "Most Popular"
        case highestRated = "Highest Rated"

        var id: String { rawValue }
    }

    private let cardWidth: CGFloat = 240
    private let cardHeight: CGFloat = 360

    // MARK: - Sorting

    private var bestMatchList: [Anime] {
        let currentYear = Calendar.current.component(.year, from: Date())

        struct Scored {
            let anime: Anime
            let score: Double
        }

        let scored: [Scored] = recommendations.map { anime in
            let tasteScore = profile.score(for: anime)

            let year = anime.airYear ?? 0
            let recencyBoost: Double
            if year >= currentYear - 1 {
                recencyBoost = 2.0       // last 1–2 years
            } else if year >= currentYear - 3 {
                recencyBoost = 1.2       // 2–3 years ago
            } else if year >= 2015 {
                recencyBoost = 0.5       // modern-ish
            } else {
                recencyBoost = 0.0
            }

            let popularityRank = anime.popularityRank ?? 9999
            let popularityBoost = max(0, 2000 - Double(popularityRank)) / 2000.0

            let total = tasteScore + recencyBoost + popularityBoost
            return Scored(anime: anime, score: total)
        }

        // Filter out *really* old and unpopular stuff
        let filtered = scored.filter { item in
            let year = item.anime.airYear ?? 0
            let pop = item.anime.popularityRank ?? 9999
            return year >= 2010 || pop <= 1500
        }

        return filtered
            .sorted { $0.score > $1.score }
            .prefix(10)
            .map { $0.anime }
    }

    private var mostPopularList: [Anime] {
        recommendations
            .sorted {
                ($0.popularityRank ?? Int.max) < ($1.popularityRank ?? Int.max)
            }
    }

    private var highestRatedList: [Anime] {
        recommendations
            .sorted {
                ($0.malScore ?? 0) > ($1.malScore ?? 0)
            }
    }

    private var sortedRecs: [Anime] {
        switch sortOption {
        case .bestMatch:
            return bestMatchList
        case .popular:
            return mostPopularList
        case .highestRated:
            return highestRatedList
        }
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            Color.aniBackground.ignoresSafeArea()

            if sortedRecs.isEmpty {
                VStack(spacing: 10) {
                    Text("No Matches Yet")
                        .font(.title2.bold())
                        .foregroundColor(Color.aniPrimaryText)

                    Text("Try running the quiz again with slightly different choices.")
                        .font(.callout)
                        .foregroundColor(Color.aniSecondaryText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 28) {

                        header

                        Picker("Sort", selection: $sortOption) {
                            ForEach(SortOption.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal, 20)

                        carousel

                        Spacer(minLength: 24)
                    }
                    .padding(.bottom, 24)
                }
            }
        }
        .sheet(item: $selectedAnime) { anime in
            NavigationStack {
                AnimeDetailView(
                    anime: anime,
                    origin: .home,
                    currentStep: .constant(0)
                )
            }
        }
        // 🔒 NO going back to quiz via nav back
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Your Matches")
                    .font(.headline)
                    .foregroundColor(Color.aniPrimaryText)
            }
        }
    }

    // MARK: - Subviews

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Top Matches For Your Taste")
                .font(.title.bold())
                .foregroundColor(Color.aniPrimaryText)

            Text("Sorted using your personalized taste profile, with newer and popular shows first.")
                .font(.callout)
                .foregroundColor(Color.aniSecondaryText)
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }

    private var carousel: some View {
        GeometryReader { outerProxy in
            let outerWidth = outerProxy.size.width

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 24) {
                    ForEach(sortedRecs) { anime in
                        GeometryReader { cardProxy in
                            let midX = cardProxy.frame(in: .global).midX
                            let center = outerProxy.frame(in: .global).midX

                            let distance = abs(center - midX)
                            let maxDist = outerWidth / 1.6
                            let scale = 1.0 - (0.15 * min(distance / maxDist, 1.0))

                            AnimeCarouselCard(
                                anime: anime,
                                width: cardWidth,
                                height: cardHeight,
                                showGenres: false
                            )
                            .scaleEffect(scale)
                            .animation(.easeOut(duration: 0.2), value: scale)
                            .onTapGesture { selectedAnime = anime }
                        }
                        .frame(width: cardWidth, height: cardHeight)
                    }
                }
                .padding(.horizontal, (outerWidth - cardWidth) / 2)
                .padding(.vertical, 20)
            }
        }
        .frame(height: cardHeight + 60)
    }
}
