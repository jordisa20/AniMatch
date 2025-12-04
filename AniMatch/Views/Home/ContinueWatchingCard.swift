//
//  ContinueWatchingCard.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/4/25.
//

import SwiftUI

struct ContinueWatchingCard: View {
    let anime: Anime

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {

            // Poster
            ZStack {
                if let url = URL(string: anime.imageUrl) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image.resizable().scaledToFill()
                        case .empty:
                            ProgressView()
                        default:
                            Rectangle().fill(Color.gray.opacity(0.3))
                        }
                    }
                } else {
                    Rectangle().fill(Color.gray.opacity(0.3))
                }
            }
            .frame(width: 130, height: 185)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(radius: 3)

            // Progress bar
            ProgressView(
                value: Double(anime.currentEpisode ?? 0),
                total: Double(anime.totalEpisodes ?? 1)
            )
            .tint(Color.aniAccent)
            .frame(width: 130)

            // Episode text
            Text("Episode \(anime.currentEpisode ?? 0)")
                .font(.caption)
                .foregroundColor(Color.aniSecondaryText)
        }
    }
}
