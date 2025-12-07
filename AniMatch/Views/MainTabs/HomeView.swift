//
//  HomeView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var watchlistModel: WatchlistModel
    
    @AppStorage("recommendRecentOnly") private var recommendRecentOnly: Bool = true

    @State private var recommended: [Anime] = []
    @State private var isLoading = true
    @State private var selectedAnime: Anime? = nil
    @State private var loadTask: Task<Void, Never>?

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

                            // QUIZ CTA
                            quizCTA

                            // RECOMMENDED SECTION
                            recommendedCarouselSection

                            // CONTINUE WATCHING
                            if !watchlistModel.continueWatching.isEmpty {
                                ContinueWatchingSection(animes: watchlistModel.continueWatching) { anime in
                                    selectedAnime = anime
                                }
                                .padding(.top, 10)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                    }
                }
            }
            .navigationDestination(item: $selectedAnime) { anime in
                AnimeDetailView(
                    anime: anime,
                    origin: .home,
                    currentStep: .constant(0)
                )
            }
            .task {
                // Cancel any existing task
                loadTask?.cancel()
                loadTask = Task {
                    await loadHomeData()
                }
            }
            .onDisappear {
                loadTask?.cancel()
            }
            .navigationTitle("AniMatch")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - QUIZ CTA
    private var quizCTA: some View {
        NavigationLink {
            TasteQuizView()
        } label: {
            HStack(spacing: 12) {
                Circle()
                    .fill(Color.aniAccent.opacity(0.2))
                    .frame(width: 40, height: 40)
                    .overlay(
                        Image(systemName: "sparkles")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(Color.aniAccent)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text("Take the Anime Match Quiz")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(Color.aniPrimaryText)

                    Text("Get personalized picks based on tropes.")
                        .font(.system(size: 13))
                        .foregroundColor(Color.aniSecondaryText)
                }

                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(Color.aniSecondaryText)
            }
            .padding()
            .background(Color.aniCardBackground)
            .cornerRadius(16)
        }
    }

    // MARK: - Load Recommendations
    private func loadHomeData() async {
        // Check if task was cancelled
        guard !Task.isCancelled else { return }
        
        isLoading = true

        do {
            let response: JikanAnimeResponse = try await JikanService.shared.fetch(.topAnime)
            
            // Check again after async call
            guard !Task.isCancelled else { return }
            
            let animes = response.data.map { Anime.fromJikan($0) }

            // Filtering logic
            if recommendRecentOnly {
                recommended = animes
                    .filter { ($0.airYear ?? 0) >= 2022 }
                    .sorted { ($0.airYear ?? 0) > ($1.airYear ?? 0) }
            } else {
                recommended = animes.sorted { ($0.airYear ?? 0) > ($1.airYear ?? 0) }
            }
        }
        catch {
            // Don't log cancellation errors - they're normal when views disappear
            if !(error is CancellationError) {
                if let urlError = error as? URLError, urlError.code == .cancelled {
                    // URL cancellation is also normal, don't log
                } else {
                    print("Error loading recommended anime:", error)
                }
            }
        }

        // Only update loading state if not cancelled
        if !Task.isCancelled {
            isLoading = false
        }
    }

    // MARK: - UI Section
    private var recommendedCarouselSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recommended For You")
                .font(.title3.weight(.semibold))
                .foregroundColor(Color.aniPrimaryText)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 18) {
                    ForEach(recommended) { anime in
                        AnimeCarouselCard(
                            anime: anime,
                            width: 200,
                            height: 300,
                            showGenres: true
                        )
                        .onTapGesture { selectedAnime = anime }
                    }
                }
                .padding(.horizontal, 4)
                .padding(.vertical, 8)
            }
        }
    }
}

#Preview { HomeView().environmentObject(WatchlistModel()) }
