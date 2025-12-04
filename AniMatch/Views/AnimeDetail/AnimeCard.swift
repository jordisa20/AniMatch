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

    @AppStorage("accentColorHex") private var accentColorHex = "#6C4DFF"
    @State private var isPressed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {

            // ---------------------------------------------------
            // MARK: POSTER (Auto-detects Asset vs URL)
            // ---------------------------------------------------
            ZStack {
                animeImage
            }
            .frame(width: 130, height: 185)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 3)
            .scaleEffect(isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isPressed)
            .onTapGesture {
                isPressed = true
                HapticFeedback.light()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                    isPressed = false
                    onTap?()
                }
            }

            // ---------------------------------------------------
            // MARK: TITLE
            // ---------------------------------------------------
            Text(anime.title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color.aniPrimaryText)
                .lineLimit(2)
                .frame(width: 130, alignment: .leading)
        }
    }

    // ---------------------------------------------------
    // MARK: - UNIVERSAL IMAGE LOADER
    // ---------------------------------------------------
    @ViewBuilder
    private var animeImage: some View {
        if anime.imageUrl.hasPrefix("http"),
           let url = URL(string: anime.imageUrl)
        {
            // LOAD FROM URL (Firebase Storage/API)
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let img):
                    img.resizable().scaledToFill()

                case .failure(_):
                    placeholder

                case .empty:
                    ProgressView()

                @unknown default:
                    placeholder
                }
            }

        } else if let uiImage = UIImage(named: anime.imageUrl) {
            // LOAD FROM ASSETS (Mock data)
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()

        } else {
            placeholder
        }
    }

    // ---------------------------------------------------
    // MARK: - Placeholder when image missing
    // ---------------------------------------------------
    private var placeholder: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.25))
            .overlay(
                Text("No Image")
                    .font(.caption)
                    .foregroundColor(Color.aniSecondaryText)
            )
    }
}

// ---------------------------------------------------
// MARK: Optional haptic helper
// ---------------------------------------------------
struct HapticFeedback {
    static func light() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
}
