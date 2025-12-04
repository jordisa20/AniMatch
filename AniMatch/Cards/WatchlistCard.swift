//
//  WatchlistCard.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/4/25.
//

import SwiftUI

struct WatchlistCard: View {
    let anime: Anime
    let isCompleted: Bool

    let onOpen: () -> Void
    let onRemove: () -> Void
    let onComplete: () -> Void

    var body: some View {
        Button(action: onOpen) {
            HStack(alignment: .top, spacing: 12) {

                // POSTER
                posterView
                    .frame(width: 70, height: 105)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                // TEXT + ACTIONS
                VStack(alignment: .leading, spacing: 6) {
                    // TITLE
                    Text(anime.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color.aniPrimaryText)
                        .lineLimit(2)

                    // GENRES
                    if let genres = anime.genres, !genres.isEmpty {
                        Text(genres.joined(separator: " • "))
                            .font(.caption)
                            .foregroundColor(Color.aniSecondaryText)
                            .lineLimit(1)
                    }

                    // EPISODE PROGRESS (if we know total + current)
                    if let current = anime.currentEpisode,
                       let total = anime.totalEpisodes,
                       total > 0 {
                        VStack(alignment: .leading, spacing: 4) {
                            ProgressView(
                                value: Double(current),
                                total: Double(total)
                            )
                            .tint(Color.aniAccent)

                            Text("Episode \(current) of \(total)")
                                .font(.caption)
                                .foregroundColor(Color.aniSecondaryText)
                        }
                        .padding(.top, 4)
                    }

                    // BUTTONS
                    HStack(spacing: 12) {
                        if isCompleted {
                            // Static completed chip
                            Text("Completed")
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.aniAccent)
                                .foregroundColor(.white)
                                .cornerRadius(999)
                        } else {
                            // Action button to mark as completed
                            Button(action: onComplete) {
                                Text("Mark Completed")
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.aniAccent)
                                    .foregroundColor(.white)
                                    .cornerRadius(999)
                            }
                        }

                        Button(role: .destructive, action: onRemove) {
                            Text("Remove")
                                .font(.caption)
                        }
                    }
                    .padding(.top, 6)
                }

                Spacer(minLength: 0)
            }
            .padding(12)
            .background(Color.aniCardBackground)
            .cornerRadius(16)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Poster Loader
    @ViewBuilder
    private var posterView: some View {
        if let url = URL(string: anime.imageUrl), anime.imageUrl.hasPrefix("http") {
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
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
        } else {
            placeholder
        }
    }

    private var placeholder: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.25))
            .overlay(
                Text("No\nImage")
                    .font(.caption2)
                    .multilineTextAlignment(.center)
                    .foregroundColor(Color.aniSecondaryText)
            )
    }
}

//#Preview {
//    ZStack {
//        Color.black.ignoresSafeArea()
//        WatchlistCard(
//            anime: Anime(
//                title: "Sousou no Frieren",
//                image: "aot",
//                genres: ["Adventure", "Drama", "Fantasy"],
//                synopsis: "Sample synopsis..."
//            ),
//            isCompleted: false,
//            onOpen: {},
//            onRemove: {},
//            onComplete: {}
//        )
//        .padding()
//    }
//    .environmentObject(WatchlistModel())
//}
