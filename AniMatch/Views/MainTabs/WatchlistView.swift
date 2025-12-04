//
//  WatchlistView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct WatchlistView: View {
    @EnvironmentObject var watchlistModel: WatchlistModel
    @State private var selectedAnime: Anime? = nil

    @AppStorage("accentColorHex") private var accentColorHex = "#6C4DFF"

    var body: some View {
        NavigationStack {
            ZStack {
                Color.aniBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 32) {

                        // ----------------------------------------------------
                        // WATCHING SECTION
                        // ----------------------------------------------------
                        if !watchlistModel.watchlist.isEmpty {
                            sectionHeader("Watching")

                            VStack(spacing: 16) {
                                ForEach(watchlistModel.watchlist) { anime in
                                    watchlistCard(anime)
                                }
                            }
                        }

                        // ----------------------------------------------------
                        // COMPLETED SECTION
                        // ----------------------------------------------------
                        if !watchlistModel.completed.isEmpty {
                            sectionHeader("Completed")

                            VStack(spacing: 16) {
                                ForEach(watchlistModel.completed) { anime in
                                    watchlistCard(anime)
                                }
                            }
                        }

                        // ----------------------------------------------------
                        // EMPTY STATE
                        // ----------------------------------------------------
                        if watchlistModel.watchlist.isEmpty && watchlistModel.completed.isEmpty {
                            VStack(spacing: 12) {
                                Text("Nothing here yet")
                                    .font(.title2.bold())
                                    .foregroundColor(Color.aniPrimaryText)

                                Text("Add anime from your Home or Quiz results!")
                                    .font(.callout)
                                    .multilineTextAlignment(.center)
                                    .foregroundColor(Color.aniSecondaryText)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 120)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("My Watchlist")
            .navigationDestination(item: $selectedAnime) { anime in
                AnimeDetailView(
                    anime: anime,
                    origin: .watchlist,
                    currentStep: .constant(0)
                )
            }
        }
    }

    // MARK: - Section Header
    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.title3.bold())
            .foregroundColor(Color.aniPrimaryText)
            .padding(.bottom, 4)
    }

    // MARK: - Watchlist Card (Figma accurate)
    private func watchlistCard(_ anime: Anime) -> some View {
        Button {
            selectedAnime = anime
        } label: {
            HStack(spacing: 14) {

                // POSTER
                Image(anime.image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 80, height: 115)
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                // TITLE + SUBTEXT
                VStack(alignment: .leading, spacing: 6) {
                    Text(anime.title)
                        .font(.headline)
                        .foregroundColor(Color.aniPrimaryText)

                    Text("Tap to view details")
                        .font(.caption)
                        .foregroundColor(Color.aniSecondaryText)
                }

                Spacer()

                // CHEVRON
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color.aniSecondaryText)
            }
            .padding(14)
            .background(Color.aniCardBackground)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.06), radius: 4, x: 0, y: 2)
        }
    }
}

#Preview {
    WatchlistView()
        .environmentObject(WatchlistModel())
}
