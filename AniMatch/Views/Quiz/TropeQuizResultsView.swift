//
//  TropeQuizResultsView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/4/25.
//

import SwiftUI

struct TropeQuizResultsView: View {
    let recommendations: [Anime]

    @State private var selectedAnime: Anime? = nil

    // Carousel sizes
    private let cardWidth: CGFloat = 240
    private let cardHeight: CGFloat = 360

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
                    ForEach(recommendations) { anime in
                        GeometryReader { cardProxy in
                            let cardFrame = cardProxy.frame(in: .global)
                            let midX = cardFrame.midX
                            let screenMidX = outerProxy.frame(in: .global).midX
                            let distance = abs(screenMidX - midX)

                            // Scale goes from 1.0 (center) down to ~0.85 on edges
                            let maxDistance = outerWidth / 1.6
                            let normalized = min(distance / maxDistance, 1.0)
                            let scale = 1.0 - (0.15 * normalized)

                            AnimeCarouselCard(anime: anime, width: cardWidth, height: cardHeight)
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
