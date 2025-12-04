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
                    VStack(alignment: .leading, spacing: 28) {

                        // -----------------------------------------
                        // WATCHLIST SECTION
                        // -----------------------------------------
                        if !watchlistModel.watchlist.isEmpty {
                            sectionTitle("Watching")

                            LazyVGrid(columns: gridLayout, spacing: 20) {
                                ForEach(watchlistModel.watchlist) { anime in
                                    watchlistCard(anime)
                                }
                            }
                            .padding(.horizontal, 4)
                        }

                        // -----------------------------------------
                        // COMPLETED SECTION
                        // -----------------------------------------
                        if !watchlistModel.completed.isEmpty {
                            sectionTitle("Completed")

                            LazyVGrid(columns: gridLayout, spacing: 20) {
                                ForEach(watchlistModel.completed) { anime in
                                    watchlistCard(anime)
                                }
                            }
                            .padding(.horizontal, 4)
                        }

                        // -----------------------------------------
                        // EMPTY STATE
                        // -----------------------------------------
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
                            .padding(.top, 80)
                        }

                        Spacer(minLength: 40)
                    }
                    .padding(.top, 16)
                }
            }
            .navigationTitle("Watchlist")
            .navigationDestination(item: $selectedAnime) { anime in
                AnimeDetailView(
                    anime: anime,
                    origin: .watchlist,
                    currentStep: .constant(0)
                )
            }
        }
    }

    // ---------------------------------------------------------
    // MARK: Grid Layout
    // ---------------------------------------------------------
    private var gridLayout: [GridItem] {
        [GridItem(.flexible()), GridItem(.flexible())]
    }

    // ---------------------------------------------------------
    // MARK: Section Title
    // ---------------------------------------------------------
    @ViewBuilder
    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.title3.bold())
            .foregroundColor(Color.aniPrimaryText)
            .padding(.horizontal, 4)
    }

    // ---------------------------------------------------------
    // MARK: Watchlist Card
    // ---------------------------------------------------------
    @ViewBuilder
    private func watchlistCard(_ anime: Anime) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            animeImage(anime)
                .frame(height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .onTapGesture {
                    selectedAnime = anime
                }

            Text(anime.title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color.aniPrimaryText)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // ---------------------------------------------------------
    // MARK: Image Loader (Assets OR URL)
    // ---------------------------------------------------------
    @ViewBuilder
    private func animeImage(_ anime: Anime) -> some View {
        if anime.imageUrl.hasPrefix("http"),
           let url = URL(string: anime.imageUrl) {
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

    // ---------------------------------------------------------
    // MARK: Placeholder Image
    // ---------------------------------------------------------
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

#Preview {
    WatchlistView()
        .environmentObject(WatchlistModel())
}
