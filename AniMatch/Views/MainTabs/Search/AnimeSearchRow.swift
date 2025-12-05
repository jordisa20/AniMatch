//
//  AnimeSearchRow.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/4/25.
//

import SwiftUI

struct AnimeSearchRow: View {
    let anime: Anime

    var body: some View {
        HStack(spacing: 12) {

            // Poster image
            AsyncImage(url: URL(string: anime.imageUrl)) { phase in
                switch phase {
                case .success(let img):
                    img.resizable().scaledToFill()
                case .empty:
                    Color.aniCardBackground
                case .failure(_):
                    Color.gray.opacity(0.3)
                @unknown default:
                    Color.gray.opacity(0.3)
                }
            }
            .frame(width: 60, height: 85)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            // Title + Genre
            VStack(alignment: .leading, spacing: 4) {
                Text(anime.title)
                    .foregroundColor(Color.aniPrimaryText)
                    .font(.system(size: 16, weight: .semibold))
                    .lineLimit(2)

                if let genres = anime.genres {
                    Text(genres.prefix(2).joined(separator: " • "))
                        .foregroundColor(Color.aniSecondaryText)
                        .font(.caption)
                }
            }

            Spacer()

            // Rating
            if let score = anime.malScore {
                Text(String(format: "%.1f", score))
                    .foregroundColor(.aniAccent)
                    .font(.system(size: 14, weight: .bold))
            }
        }
        .padding(10)
        .background(Color.aniCardBackground)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}
