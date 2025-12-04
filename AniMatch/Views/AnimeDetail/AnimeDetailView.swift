//
//  AnimeDetailView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct AnimeDetailView: View {
    let anime: Anime
    let origin: AnimeDetailOrigin

    @Binding var currentStep: Int
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var watchlistModel: WatchlistModel

    @AppStorage("accentColorHex") private var accentColorHex = "#6C4DFF"

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {

                // POSTER IMAGE
                posterSection

                // TITLE + GENRES
                VStack(spacing: 6) {
                    Text(anime.title)
                        .font(.title.bold())
                        .multilineTextAlignment(.center)
                        .foregroundColor(Color.aniPrimaryText)

                    if let genres = anime.genres {
                        Text(genres.joined(separator: " • "))
                            .font(.callout)
                            .foregroundColor(Color.aniSecondaryText)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.horizontal, 16)

                // SYNOPSIS
                if let summary = anime.summary {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Synopsis")
                            .font(.headline)
                            .foregroundColor(Color.aniPrimaryText)

                        Text(summary)
                            .font(.body)
                            .foregroundColor(Color.aniPrimaryText.opacity(0.9))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, 20)
                }

                // BUTTONS
                VStack(spacing: 14) {
                    watchlistButton
                    completedButton
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .padding(.top, 20)
        }
        .background(Color.aniBackground.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .toolbar { backButton }
    }

    // MARK: Poster Section (Updated Universal Loader)
    private var posterSection: some View {
        ZStack {
            animePoster
        }
        .frame(width: 260, height: 360)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.25), radius: 12, x: 0, y: 8)
        .padding(.top, 10)
    }

    // MARK: - Universal Image Loader (Asset or URL)
    @ViewBuilder
    private var animePoster: some View {
        if anime.imageUrl.hasPrefix("http"),
           let url = URL(string: anime.imageUrl) {

            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let img):
                    img.resizable().scaledToFill()

                case .failure(_):
                    posterPlaceholder

                case .empty:
                    ProgressView()

                @unknown default:
                    posterPlaceholder
                }
            }

        } else if let uiImage = UIImage(named: anime.imageUrl) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()

        } else {
            posterPlaceholder
        }
    }

    // MARK: Poster Placeholder
    private var posterPlaceholder: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.3))
            .overlay(
                Text("No Image")
                    .foregroundColor(Color.aniSecondaryText)
            )
    }

    // MARK: Watchlist Button
    private var watchlistButton: some View {
        Button {
            if watchlistModel.watchlist.contains(anime) {
                watchlistModel.removeFromWatchlist(anime)
            } else {
                watchlistModel.addToWatchlist(anime)
            }
        } label: {
            Text(
                watchlistModel.watchlist.contains(anime)
                ? "Remove from Watchlist"
                : "Add to Watchlist"
            )
            .font(.system(size: 17, weight: .semibold))
            .frame(maxWidth: .infinity, minHeight: 50)
            .foregroundColor(.white)
            .background(Color.aniAccent)
            .cornerRadius(12)
        }
    }

    // MARK: Completed Button
    private var completedButton: some View {
        Button {
            if !watchlistModel.completed.contains(anime) {
                watchlistModel.addToCompleted(anime)
            }
        } label: {
            Text(
                watchlistModel.completed.contains(anime)
                ? "Completed ✓"
                : "Mark as Completed"
            )
            .font(.system(size: 17, weight: .semibold))
            .frame(maxWidth: .infinity, minHeight: 50)
            .foregroundColor(.white)
            .background(Color.aniAccent)
            .cornerRadius(12)
        }
        .disabled(watchlistModel.completed.contains(anime))
    }

    // MARK: Back Button
    private var backButton: some ToolbarContent {
        ToolbarItem(placement: .navigationBarLeading) {
            Button(action: handleBack) {
                Image(systemName: "chevron.left")
                    .font(.title3.weight(.medium))
                    .foregroundColor(Color.aniAccent)
            }
        }
    }

    private func handleBack() {
        switch origin {
        case .quizResults:
            currentStep = 5
        case .home, .watchlist:
            dismiss()
        }
    }
}


// MARK: - PREVIEW
#Preview {
    AnimeDetailView(
        anime: Anime(
            title: "Attack on Titan",
            image: "aot",
            genres: ["Action", "Thriller"],
            synopsis: "Sample synopsis..."
        ),
        origin: .home,
        currentStep: .constant(0)
    )
    .environmentObject(WatchlistModel())
}
