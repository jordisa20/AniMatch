//
//  TropeQuizResultsView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/4/25.
//

import SwiftUI

struct TropeQuizResultsView: View {
    let recommendations: [Anime]
    let selectedTropes: [String] = []   // optional for later Firebase use

    @State private var selectedAnime: Anime? = nil

    // Sort state
    @State private var sortOption: SortOption = .bestMatch

    private let cardWidth: CGFloat = 240
    private let cardHeight: CGFloat = 360

    // Enum for sort types
    enum SortOption: String, CaseIterable, Identifiable {
        case bestMatch = "Best Match"
        case popular = "Most Popular"
        case highestRated = "Highest Rated"

        var id: String { rawValue }
    }

    // Sorted recommendations based on selected sort
    private var sortedRecommendations: [Anime] {
        switch sortOption {
        case .bestMatch:
            // Keep the incoming order (your scoring already did this)
            return recommendations
        case .popular:
            // lower popularityRank = more popular
            return recommendations.sorted {
                let r1 = $0.popularityRank ?? Int.max
                let r2 = $1.popularityRank ?? Int.max
                return r1 < r2
            }
        case .highestRated:
            return recommendations.sorted {
                let s1 = $0.malScore ?? 0
                let s2 = $1.malScore ?? 0
                return s1 > s2
            }
        }
    }


    var body: some View {
        ZStack {
            Color.aniBackground.ignoresSafeArea()

            if recommendations.isEmpty {
                VStack(spacing: 10) {
                    Text("No Matches Yet")
                        .font(.title2.bold())
                        .foregroundColor(Color.aniPrimaryText)

                    Text("Try tweaking your trope selections and run the quiz again.")
                        .font(.callout)
                        .foregroundColor(Color.aniSecondaryText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 28) {

                        // Header
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Top Matches For Your Tropes")
                                .font(.title.bold())
                                .foregroundColor(Color.aniPrimaryText)

                            Text("Scroll to explore your best-fitting anime picks.")
                                .font(.callout)
                                .foregroundColor(Color.aniSecondaryText)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 10)
                        
                        // Sort toggle
                        Picker("Sort", selection: $sortOption) {
                            ForEach(SortOption.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal, 20)
                        .padding(.top, 4)

                        // Carousel
                        carouselSection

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
                    origin: .home,          // coming from discovery
                    currentStep: .constant(0)
                )
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Your Matches")
                    .font(.headline)
                    .foregroundColor(Color.aniPrimaryText)
            }
        }
    }

    // MARK: - Carousel Section

    private var carouselSection: some View {
        GeometryReader { outerProxy in
            let outerWidth = outerProxy.size.width

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 24) {
                    ForEach(sortedRecommendations) { anime in
                        GeometryReader { cardProxy in
                            let cardFrame = cardProxy.frame(in: .global)
                            let midX = cardFrame.midX
                            let screenMidX = outerProxy.frame(in: .global).midX
                            let distance = abs(screenMidX - midX)

                            // Scale goes from 1.0 (center) down to ~0.85 on edges
                            let maxDistance = outerWidth / 1.6
                            let normalized = min(distance / maxDistance, 1.0)
                            let scale = 1.0 - (0.15 * normalized)

                            AnimeCarouselCard(anime: anime, width: cardWidth, height: cardHeight, showGenres: false)
                                .scaleEffect(scale)
                                .animation(.easeOut(duration: 0.2), value: scale)
                                .onTapGesture {
                                    selectedAnime = anime
                                }
                        }
                        .frame(width: cardWidth, height: cardHeight)
                    }
                }
                // Center first and last card
                .padding(.horizontal, (outerWidth - cardWidth) / 2)
                .padding(.vertical, 20)
            }
        }
        .frame(height: cardHeight + 60)
    }
}
