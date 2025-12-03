//
//  AnimeDetailView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct AnimeDetailView: View {
    let anime: Anime
    let origin: AnimeDetailOrigin   // .home, .watchlist, .quizResults
    
    @Binding var currentStep: Int    // only used if coming from quiz
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var watchlistModel: WatchlistModel
    
    @State private var addedToWatchlist = false
    @State private var markedCompleted = false
    
    var body: some View {
        ZStack {
            Color.aniBackground
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    // Poster
                    Image(anime.image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 230, height: 330)
                        .cornerRadius(18)
                        .shadow(radius: 12)
                        .padding(.top, 10)
                    
                    // Title
                    Text(anime.title)
                        .font(AniFont.title2)
                        .bold()
                        .foregroundColor(Color.aniPrimaryText)
                        .multilineTextAlignment(.center)
                    
                    // Genres
                    Text(anime.genres.joined(separator: " • "))
                        .foregroundColor(Color.aniSecondaryText)
                        .font(AniFont.callout)
                        .multilineTextAlignment(.center)
                    
                    // Synopsis
                    Text(anime.synopsis)
                        .foregroundColor(Color.aniPrimaryText)
                        .padding(.horizontal)
                        .font(AniFont.body)

                    // Buttons
                    VStack(spacing: 14) {
                        // WATCHLIST BUTTON
                        Button(action: {
                            watchlistModel.addToWatchlist(anime)
                            addedToWatchlist = true
                        }) {
                            Text(
                                addedToWatchlist ||
                                watchlistModel.watchlist.contains(anime)
                                ? "Added to Watchlist ✓"
                                : "Add to Watchlist"
                            )
                            .frame(maxWidth: .infinity)
                            .padding()
                            .font(AniFont.buttonPrimary)
                            .background(Color.aniAccent)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        .disabled(addedToWatchlist ||
                                  watchlistModel.watchlist.contains(anime))
                        
                        // COMPLETED BUTTON
                        Button(action: {
                            watchlistModel.markCompleted(anime)
                            markedCompleted = true
                        }) {
                            Text(
                                markedCompleted ||
                                watchlistModel.completed.contains(anime)
                                ? "Marked Completed ✓"
                                : "Mark as Completed"
                            )
                            .frame(maxWidth: .infinity)
                            .padding()
                            .font(AniFont.buttonPrimary)
                            .background(Color.aniAccent)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        .disabled(markedCompleted ||
                                  watchlistModel.completed.contains(anime))
                        
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 40)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: handleBack) {
                    Image(systemName: "chevron.left")
                        .foregroundColor(Color.aniPrimaryText)
                        .font(.title3)
                }
            }
        }
    }
    
    // MARK: - BACK LOGIC
    private func handleBack() {
        switch origin {
        case .quizResults:
            // When shown from quiz (case 6), just bump step back to results
            currentStep = 5
        case .home, .watchlist:
            dismiss()
        }
    }
}
