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

    var body: some View {
        NavigationStack {
            ZStack {
                Color.aniBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 24) {

                        // WATCHING SECTION
                        if !watchlistModel.watchlist.isEmpty {
                            sectionHeader("Watching")

                            LazyVStack(spacing: 16) {
                                ForEach(watchlistModel.watchlist) { anime in
                                    WatchlistCard(
                                        anime: anime,
                                        isCompleted: false,
                                        onOpen: { selectedAnime = anime },
                                        onRemove: {
                                            watchlistModel.removeFromWatchlist(anime)
                                        },
                                        onComplete: {
                                            watchlistModel.addToCompleted(anime)
                                        }
                                    )
                                }
                            }
                        }

                        // COMPLETED SECTION
                        if !watchlistModel.completed.isEmpty {
                            sectionHeader("Completed")

                            LazyVStack(spacing: 16) {
                                ForEach(watchlistModel.completed) { anime in
                                    WatchlistCard(
                                        anime: anime,
                                        isCompleted: true,
                                        onOpen: { selectedAnime = anime },
                                        onRemove: {
                                            watchlistModel.removeFromCompleted(anime)
                                        },
                                        onComplete: { /* no-op in completed */ }
                                    )
                                }
                            }
                        }

                        // EMPTY STATE
                        if watchlistModel.watchlist.isEmpty &&
                            watchlistModel.completed.isEmpty {

                            VStack(spacing: 12) {
                                Text("Your watchlist is empty")
                                    .font(.title3.weight(.semibold))
                                    .foregroundColor(Color.aniPrimaryText)

                                Text("Start adding anime to track your progress!")
                                    .font(.callout)
                                    .foregroundColor(Color.aniSecondaryText)
                            }
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.top, 80)
                        }

                        Spacer(minLength: 32)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Watchlist")
            .navigationBarTitleDisplayMode(.inline)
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
    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.title3.bold())
            .foregroundColor(Color.aniPrimaryText)
            .padding(.top, 4)
    }
}

#Preview {
    WatchlistView()
        .environmentObject(WatchlistModel())
}
