//
//  AnimeCard.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/3/25.
//

import SwiftUI

struct AnimeCard: View {
    let anime: Anime
    let onTap: (() -> Void)?

    var body: some View {
        VStack(spacing: 6) {

            // MARK: - POSTER (with fallback image)
            if let uiImage = UIImage(named: anime.image) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 110, height: 170)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .shadow(color: Color.aniAccent.opacity(0.25), radius: 6, x: 0, y: 3)
                    .onTapGesture {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                            onTap?()
                        }
                    }
            } else {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 110, height: 170)
                    .overlay(
                        Text("No Image")
                            .font(AniFont.caption)
                            .foregroundColor(Color.aniSecondaryText)
                    )
                    .onTapGesture {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                            onTap?()
                        }
                    }
            }

            // MARK: - ANIME TITLE
            Text(anime.title)
                .font(AniFont.caption)
                .foregroundColor(Color.aniPrimaryText)
                .frame(width: 110)
                .multilineTextAlignment(.center)
        }
    }
}
