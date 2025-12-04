//
//  HomeView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var watchlistModel: WatchlistModel

    @State private var recommended: [Anime] = []
    @State private var continueWatching: [Anime] = []   // Optional: load from Firebase later

    @State private var isLoading = true
    @State private var selectedAnime: Anime? = nil

    var body: some View {
        NavigationStack {
            ZStack {
                Color.aniBackground.ignoresSafeArea()

                if isLoading {
                    ProgressView("Loading recommendations…")
                        .foregroundColor(Color.aniPrimaryText)
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 28) {
                            
                            // START QUIZ BUTTON (unchanged)
                            NavigationLink {
                                QuizView()
                            } label: {
                                Text("Start Anime Quiz")
                                    .font(.system(size: 18, weight: .semibold))
                                    .frame(maxWidth: .infinity, minHeight: 50)
                                    .foregroundColor(.white)
                                    .background(Color.aniAccent)
                                    .cornerRadius(12)
                            }
                            .padding(.top, 8)
                            
                            // RECOMMENDED SECTION
                            homeSection(
                                title: "Recommended For You",
                                animes: recommended
                            )
                            
                            // CONTINUE WATCHING (real data now)
                            if !watchlistModel.continueWatching.isEmpty {
                                ContinueWatchingSection(animes: watchlistModel.continueWatching)
                                    .padding(.top, 10)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                    }
                }
            }
            .navigationTitle("AniMatch")
            .navigationBarTitleDisplayMode(.large)
            .navigationDestination(item: $selectedAnime) { anime in
                AnimeDetailView(
                    anime: anime,
                    origin: .home,
                    currentStep: .constant(0)
                )
            }
            .task {
                await loadHomeData()
            }
        }
    }

    // MARK: - Home Section Component
    private func homeSection(title: String, animes: [Anime]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.title3.weight(.semibold))
                .foregroundColor(Color.aniPrimaryText)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(animes) { anime in
                        AnimeCard(anime: anime) {
                            selectedAnime = anime
                        }
                    }
                }
                .padding(.horizontal, 4)
            }
        }
    }

    // MARK: - Load API Data
    private func loadHomeData() async {
        do {
            isLoading = true
            let result: JikanAnimeResponse = try await JikanService.shared.fetch(.topAnime)
            recommended = result.data.map { Anime.fromJikan($0) }
            isLoading = false
        } catch {
            print("Home API Error:", error)
            isLoading = false
        }
    }
}

#Preview {
    HomeView()
}
