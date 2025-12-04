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

    @State private var addedToWatchlist = false
    @State private var markedCompleted = false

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

                    Text(anime.genres.joined(separator: " • "))
                        .font(.callout)
                        .foregroundColor(Color.aniSecondaryText)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 16)

                // SYNOPSIS
                VStack(alignment: .leading, spacing: 8) {
                    Text("Synopsis")
                        .font(.headline)
                        .foregroundColor(Color.aniPrimaryText)

                    Text(anime.synopsis)
                        .font(.body)
                        .foregroundColor(Color.aniPrimaryText.opacity(0.9))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 20)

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

    // MARK: Poster Section
    private var posterSection: some View {
        Image(anime.image)
            .resizable()
            .scaledToFill()
            .frame(width: 260, height: 360)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: Color.black.opacity(0.25), radius: 12, x: 0, y: 8)
            .padding(.top, 10)
    }

    // MARK: Buttons
    private var watchlistButton: some View {
        Button {
            watchlistModel.addToWatchlist(anime)
            addedToWatchlist = true
        } label: {
            Text(
                addedToWatchlist || watchlistModel.watchlist.contains(anime)
                ? "Added ✓"
                : "Add to Watchlist"
            )
            .font(.system(size: 17, weight: .semibold))
            .frame(maxWidth: .infinity, minHeight: 50)
            .foregroundColor(.white)
            .background(Color.aniAccent)
            .cornerRadius(12)
        }
        .disabled(addedToWatchlist || watchlistModel.watchlist.contains(anime))
    }

    private var completedButton: some View {
        Button {
            watchlistModel.markCompleted(anime)
            markedCompleted = true
        } label: {
            Text(
                markedCompleted || watchlistModel.completed.contains(anime)
                ? "Marked Completed ✓"
                : "Mark as Completed"
            )
            .font(.system(size: 17, weight: .semibold))
            .frame(maxWidth: .infinity, minHeight: 50)
            .foregroundColor(.white)
            .background(Color.aniAccent)
            .cornerRadius(12)
        }
        .disabled(markedCompleted || watchlistModel.completed.contains(anime))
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
        case .quizResults: currentStep = 5
        case .home, .watchlist: dismiss()
        }
    }
}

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
