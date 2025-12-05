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
    
    // Loaded from Jikan detail API
    @State private var detailedAnime: JikanAnime? = nil
    @State private var isLoadingDetail = true
    
    @Binding var currentStep: Int
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var watchlistModel: WatchlistModel
    
    private var liveAnime: Anime {
        if let found = watchlistModel.watchlist.first(where: { $0.id == anime.id }) {
            return found
        }
        if let found = watchlistModel.completed.first(where: { $0.id == anime.id }) {
            return found
        }
        return anime
    }
    
    @AppStorage("accentColorHex") private var accentColorHex = "#6C4DFF"
    
    var body: some View {
        ZStack {
            Color.aniBackground.ignoresSafeArea()
            
            if isLoadingDetail {
                ProgressView("Loading anime details…")
                    .padding()
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        
                        // POSTER IMAGE
                        posterSection
                        
                        // TITLE + GENRES
                        VStack(spacing: 6) {
                            Text(detailedAnime?.title ?? anime.title)
                                .font(.title.bold())
                                .multilineTextAlignment(.center)
                                .foregroundColor(Color.aniPrimaryText)
                            
                            let genreList =
                            detailedAnime?.genres?.map { $0.name }
                            ?? anime.genres
                            ?? []
                            
                            if !genreList.isEmpty {
                                Text(genreList.joined(separator: " • "))
                                    .font(.callout)
                                    .foregroundColor(Color.aniSecondaryText)
                                    .multilineTextAlignment(.center)
                            }
                        }
                        .padding(.horizontal, 16)
                        
                        // SYNOPSIS
                        if let summary = detailedAnime?.synopsis ?? anime.summary {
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
                        // MARK: Episode Progress
                        if let total = detailedAnime?.episodes ?? anime.totalEpisodes {
                            episodeProgressSection(totalEpisodes: total)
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
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar { backButton }
        .task {
            await loadDetail()
        }
    }
    
    // MARK: - Load Jikan Detail API
    private func loadDetail() async {
        guard let id = Int(anime.id) else {
            isLoadingDetail = false
            return
        }
        
        do {
            detailedAnime = try await JikanService.shared.fetchDetail(for: id)
            isLoadingDetail = false
        } catch {
            print("Detail API Error:", error)
            isLoadingDetail = false
        }
    }
    
    // MARK: Poster Section
    private var posterSection: some View {
        ZStack {
            animePoster
        }
        .frame(width: 260, height: 360)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.25), radius: 12, x: 0, y: 8)
        .padding(.top, 10)
    }
    
    // MARK: - Poster Image Loader
    @ViewBuilder
    private var animePoster: some View {
        let posterUrl = detailedAnime?.posterUrl ?? anime.imageUrl
        
        if let url = URL(string: posterUrl) {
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
    
    private var posterPlaceholder: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.3))
            .overlay(
                Text("No Image")
                    .foregroundColor(Color.aniSecondaryText)
            )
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
    
    private func updateEpisode(_ episode: Int) {
        var updated = liveAnime
        updated.currentEpisode = episode
        watchlistModel.updateEpisodeProgress(for: updated, episode: episode)
    }
    
    // MARK: Episode Progress Section
    @ViewBuilder
    private func episodeProgressSection(totalEpisodes: Int) -> some View {
        
        VStack(alignment: .leading, spacing: 16) {
            
            Text("Episode Progress")
                .font(.headline)
                .foregroundColor(Color.aniPrimaryText)
            
            // Use LIVE value, not the stale original anime
            ProgressView(
                value: Double(liveAnime.currentEpisode ?? 0),
                total: Double(totalEpisodes)
            )
            .tint(Color.aniAccent)
            .padding(.vertical, 4)
            
            Text("Episode \(liveAnime.currentEpisode ?? 0) of \(totalEpisodes)")
                .font(.callout)
                .foregroundColor(Color.aniSecondaryText)
            
            Stepper(
                "Update Episode",
                value: Binding(
                    get: { liveAnime.currentEpisode ?? 0 },
                    set: { newValue in
                        updateEpisode(newValue)
                    }
                ),
                in: 0...totalEpisodes
            )
            .padding(.top, 6)
        }
        .padding(.horizontal, 20)
    }
}

// MARK: - Buttons
extension AnimeDetailView {

    private var buttonsSection: some View {
        VStack(spacing: 14) {
            watchlistButton
            completedButton
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 40)
    }

    private var watchlistButton: some View {
        let isInWatchlist = watchlistModel.watchlist.contains { $0.id == liveAnime.id }

        return Button {
            if isInWatchlist {
                watchlistModel.removeFromWatchlist(liveAnime)
            } else {
                watchlistModel.addToWatchlist(liveAnime)
            }
        } label: {
            Text(isInWatchlist ? "Added ✓" : "Add to Watchlist")
                .font(.system(size: 17, weight: .semibold))
                .frame(maxWidth: .infinity, minHeight: 50)
                .foregroundColor(.white)
                .background(Color.aniAccent)
                .cornerRadius(12)
        }
    }

    private var completedButton: some View {
        let isCompleted = watchlistModel.completed.contains { $0.id == liveAnime.id }

        return Button {
            if !isCompleted {
                watchlistModel.addToCompleted(liveAnime)
            }
        } label: {
            Text(isCompleted ? "Completed ✓" : "Mark as Completed")
                .font(.system(size: 17, weight: .semibold))
                .frame(maxWidth: .infinity, minHeight: 50)
                .foregroundColor(.white)
                .background(Color.aniAccent)
                .cornerRadius(12)
        }
        .disabled(isCompleted)
    }
}


//#Preview {
//    AnimeDetailView(
//        anime: Anime(
//            title: "Attack on Titan",
//            image: "aot",
//            genres: ["Action", "Thriller"],
//            synopsis: "Sample synopsis..."
//        ),
//        origin: .home,
//        currentStep: .constant(0)
//    )
//    .environmentObject(WatchlistModel())
//}
