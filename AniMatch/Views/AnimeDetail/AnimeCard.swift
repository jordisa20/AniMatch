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

            // POSTER IMAGE
            ZStack {
                if let uiImage = UIImage(named: anime.image) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                } else {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .overlay(
                            Text("No Image")
                                .font(.caption)
                                .foregroundColor(Color.aniSecondaryText)
                        )
                }
            }
            .frame(width: 130, height: 185)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 3)
            .scaleEffect(isPressed ? 0.96 : 1.0)                   // tap animation
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isPressed)
            .onTapGesture {
                isPressed = true
                HapticFeedback.light()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                    isPressed = false
                    onTap?()
                }
            }

            // TITLE
            Text(anime.title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color.aniPrimaryText)
                .lineLimit(2)
                .frame(width: 130, alignment: .leading)
        }
    }
}

// Optional small haptic helper
struct HapticFeedback {
    static func light() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
}
