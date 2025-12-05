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
                            
                            // Trope Quiz CTA
                            NavigationLink {
                                TropeQuizView()
                            } label: {
                                HStack(alignment: .center, spacing: 12) {
                                    ZStack {
                                        Circle()
                                            .fill(Color.aniAccent.opacity(0.18))
                                            .frame(width: 40, height: 40)

                                        Image(systemName: "sparkles")
                                            .font(.system(size: 18, weight: .semibold))
                                            .foregroundColor(.aniAccent)
                                    }

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Take the Anime Match Quiz")
                                            .font(.system(size: 17, weight: .semibold))
                                            .foregroundColor(Color.aniPrimaryText)

                                        Text("Get picks based on your favorite tropes.")
                                            .font(.system(size: 13, weight: .regular))
                                            .foregroundColor(Color.aniSecondaryText)
                                    }

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundColor(Color.aniSecondaryText)
                                }
                                .padding(.vertical, 14)
                                .padding(.horizontal, 16)
                                .background(Color.aniCardBackground)
                                .cornerRadius(16)
                                .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 4)
                            }
                            .padding(.top, 8)
                            
                            // RECOMMENDED SECTION
                            recommendedCarouselSection
                            
                            // CONTINUE WATCHING (real data now)
                            if !watchlistModel.continueWatching.isEmpty {
                                ContinueWatchingSection(animes: watchlistModel.continueWatching) { anime in
                                    selectedAnime = anime   // 👈 Now navigation works
                                }                                    .padding(.top, 10)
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
        isLoading = true

        do {
            // 1) Try to use last quiz results
            if let latest = try await QuizResultStore.shared.fetchLatestQuiz(),
               !latest.recommendations.isEmpty {
                recommended = latest.recommendations
            } else {
                // 2) Fall back to Jikan top anime
                let result: JikanAnimeResponse = try await JikanService.shared.fetch(.topAnime)
                recommended = result.data.map { Anime.fromJikan($0) }
            }
        } catch {
            print("Home load error:", error)

            // Final fallback — at least try to load from Jikan
            do {
                let result: JikanAnimeResponse = try await JikanService.shared.fetch(.topAnime)
                recommended = result.data.map { Anime.fromJikan($0) }
            } catch {
                print("Jikan fallback error:", error)
            }
        }

        isLoading = false
    }
    
    // MARK: - Recommended Carousel using AnimeCarouselCard
    private var recommendedCarouselSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recommended For You")
                .font(.title3.weight(.semibold))
                .foregroundColor(Color.aniPrimaryText)
                .padding(.horizontal, 4)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 18) {
                    ForEach(recommended) { anime in
                        AnimeCarouselCard(
                            anime: anime,
                            width: 200,     // a little smaller than the Trope screen
                            height: 300,
                            showGenres: true
                        )
                        .onTapGesture {
                            selectedAnime = anime
                        }
                    }
                }
                .padding(.horizontal, 4)
                .padding(.vertical, 8)
            }
        }
    }
}

#Preview {
    HomeView()
}
