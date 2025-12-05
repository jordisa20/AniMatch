//
//  AnimeCarouselCard.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/4/25.
//

import SwiftUI

struct AnimeCarouselCard: View {
    let anime: Anime
    let width: CGFloat
    let height: CGFloat
    let showGenres: Bool

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Poster
            poster

            // Gradient overlay + text
            LinearGradient(
                colors: [
                    Color.black.opacity(0.0),
                    Color.black.opacity(0.7)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

            VStack(alignment: .leading, spacing: 6) {
                Text(anime.title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(2)

                if showGenres, let genres = anime.genres, !genres.isEmpty {
                    Text(genres.prefix(3).joined(separator: " • "))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.85))
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 14)
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: Color.black.opacity(0.22), radius: 16, x: 0, y: 10)
    }

    // MARK: Poster loader

    @ViewBuilder
    private var poster: some View {
        if let url = URL(string: anime.imageUrl), anime.imageUrl.hasPrefix("http") {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let img):
                    img.resizable()
                        .scaledToFill()
                case .failure(_):
                    placeholder
                case .empty:
                    ZStack {
                        Color.aniCardBackground
                        ProgressView()
                    }
                @unknown default:
                    placeholder
                }
            }
        } else if let uiImage = UIImage(named: anime.imageUrl) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
        } else {
            placeholder
        }
    }

    private var placeholder: some View {
        ZStack {
            Color.aniCardBackground
            Text("No Image")
                .font(.caption)
                .foregroundColor(Color.aniSecondaryText)
        }
    }
}
