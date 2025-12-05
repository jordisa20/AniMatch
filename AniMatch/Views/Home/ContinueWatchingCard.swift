//
//  ContinueWatchingCard.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/4/25.
//

import SwiftUI

struct ContinueWatchingCard: View {
    let anime: Anime

    private let cardWidth: CGFloat = 200
    private let cardHeight: CGFloat = 300

    var body: some View {
        VStack(spacing: 8) {

            // Poster card (no overlay)
            AnimeCarouselCard(
                anime: anime,
                width: cardWidth,
                height: cardHeight,
                showGenres: false
            )

            // Progress bar BELOW poster
            if let current = anime.currentEpisode,
               let total = anime.totalEpisodes,
               total > 0
            {
                VStack(spacing: 4) {

                    ProgressView(
                        value: Double(current),
                        total: Double(total)
                    )
                    .progressViewStyle(.linear)
                    .tint(Color.aniAccent)
                    .frame(height: 6)

                    Text("Ep \(current) / \(total)")
                        .font(.caption)
                        .foregroundColor(Color.aniSecondaryText)
                }
                .frame(maxWidth: cardWidth)
            }
        }
        .frame(width: cardWidth)
    }
}
