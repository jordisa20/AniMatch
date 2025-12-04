//
//  ContinueWatchingCard.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/4/25.
//

import SwiftUI

struct ContinueWatchingCard: View {
    let anime: Anime
    let onTap: () -> Void

    private var progress: Double {
        guard
            let current = anime.currentEpisode,
            let total = anime.totalEpisodes,
            total > 0
        else { return 0 }
        return Double(current) / Double(total)
    }

    private var progressText: String {
        guard
            let current = anime.currentEpisode,
            let total = anime.totalEpisodes,
            total > 0
        else { return "Not started" }

        let percent = Int((Double(current) / Double(total)) * 100)
        return "Ep \(current) of \(total) • \(percent)%"
    }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {

                ZStack(alignment: .bottomLeading) {
                    // Poster image
                    AsyncImage(url: URL(string: anime.imageUrl)) { phase in
                        switch phase {
                        case .success(let img):
                            img.resizable().scaledToFill()
                        case .empty:
                            ProgressView()
                        default:
                            Rectangle().fill(Color.gray.opacity(0.3))
                        }
                    }
                    .frame(width: 140, height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .shadow(radius: 4)

                    // Progress bar overlay
                    VStack(alignment: .leading, spacing: 4) {
                        ProgressView(value: progress)
                            .progressViewStyle(.linear)
                            .tint(Color.aniAccent)

                        Text(progressText)
                            .font(.caption2)
                            .foregroundColor(.white)
                            .shadow(radius: 2)
                    }
                    .padding(8)
                    .background(
                        LinearGradient(
                            colors: [Color.black.opacity(0.7), Color.black.opacity(0.0)],
                            startPoint: .bottom,
                            endPoint: .top
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    )
                }

                // Title under card
                Text(anime.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color.aniPrimaryText)
                    .lineLimit(2)
                    .frame(width: 140, alignment: .leading)
            }
        }
        .buttonStyle(.plain)
    }
}
