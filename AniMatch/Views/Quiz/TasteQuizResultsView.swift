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

    // Snapshot of taste profile at time of quiz
    @State private var profile: TasteProfile = TasteProfileStore.shared.currentProfile()

    private let cardWidth: CGFloat = 240
    private let cardHeight: CGFloat = 360

    enum SortOption: String, CaseIterable, Identifiable {
        case bestMatch = "Best Match"
        case popular = "Most Popular"
        case highestRated = "Highest Rated"

        var id: String { rawValue }
    }

    private var sortedRecs: [Anime] {
        switch sortOption {
        case .bestMatch:
            return recommendations.sorted {
                profile.score(for: $0) > profile.score(for: $1)
            }

        case .popular:
            return recommendations.sorted {
                ($0.popularityRank ?? .max) < ($1.popularityRank ?? .max)
            }

        case .highestRated:
            return recommendations.sorted {
                ($0.malScore ?? 0) > ($1.malScore ?? 0)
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

                    Text("Try taking the quiz again and adjust what you picked.")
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
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Your Matches")
                    .font(.headline)
                    .foregroundColor(Color.aniPrimaryText)
            }
        }
    }

    // MARK: - Sections

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Top Matches For Your Taste")
                .font(.title.bold())
                .foregroundColor(Color.aniPrimaryText)

            Text("Ranked using your AniMatch taste profile.")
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
                            let normalized = min(distance / maxDist, 1.0)
                            let scale = 1.0 - (0.15 * normalized)

                            AnimeCarouselCard(
                                anime: anime,
                                width: cardWidth,
                                height: cardHeight,
                                showGenres: false
                            )
                            .scaleEffect(scale)
                            .animation(.easeOut(duration: 0.2), value: scale)
                            .onTapGesture {
                                selectedAnime = anime
                            }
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
