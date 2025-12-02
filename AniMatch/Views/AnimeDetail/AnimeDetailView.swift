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
            LinearGradient(colors: [.purple, .black],
                           startPoint: .top,
                           endPoint: .bottom)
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
                        .font(.title)
                        .bold()
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    
                    // Genres
                    Text(anime.genres.joined(separator: " • "))
                        .foregroundColor(.white.opacity(0.8))
                        .font(.callout)
                        .multilineTextAlignment(.center)
                    
                    // Synopsis
                    Text(anime.synopsis)
                        .foregroundColor(.white.opacity(0.85))
                        .padding(.horizontal)
                        .font(.body)
                    
                    // Buttons
                    VStack(spacing: 14) {
                        
                        // WATCHLIST BUTTON
                        Button(action: {
                            watchlistModel.addToWatchlist(anime)
                            addedToWatchlist = true
                        }) {
                            Text(addedToWatchlist ||
                                 watchlistModel.watchlist.contains(anime)
                                 ? "Added to Watchlist ✓"
                                 : "Add to Watchlist")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.white.opacity(0.9))
                                .foregroundColor(.purple)
                                .cornerRadius(12)
                        }
                        .disabled(addedToWatchlist ||
                                  watchlistModel.watchlist.contains(anime))
                        
                        // COMPLETED BUTTON
                        Button(action: {
                            watchlistModel.markCompleted(anime)
                            markedCompleted = true
                        }) {
                            Text(markedCompleted ||
                                 watchlistModel.completed.contains(anime)
                                 ? "Marked Completed ✓"
                                 : "Mark as Completed")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.white.opacity(0.9))
                                .foregroundColor(.purple)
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
                        .foregroundColor(.white)
                        .font(.title3)
                }
            }
        }
    }
    
    
    // MARK: - BACK LOGIC
    private func handleBack() {
        switch origin {
        case .quizResults:
            currentStep = 5    // Return to Quiz Results
        case .home, .watchlist:
            dismiss()          // Return to Home or Watchlist
        }
    }
}

