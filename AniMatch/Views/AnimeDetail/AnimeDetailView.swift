//
//  AnimeDetailView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct AnimeDetailView: View {
    let anime: Anime
    @Binding var currentStep: Int     // so Back button works
    
    @State private var addedToWatchlist = false
    @State private var markedCompleted = false
    
    var body: some View {
        ZStack {
            LinearGradient(colors: [.purple, .black], startPoint: .top, endPoint: .bottom)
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
                        
                        Button(action: {
                            addedToWatchlist = true
                        }) {
                            Text(addedToWatchlist ? "Added to Watchlist ✓" : "Add to Watchlist")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.white.opacity(0.9))
                                .foregroundColor(.purple)
                                .cornerRadius(12)
                        }
                        .disabled(addedToWatchlist)
                        
                        Button(action: {
                            markedCompleted = true
                        }) {
                            Text(markedCompleted ? "Marked Completed ✓" : "Mark as Completed")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.white.opacity(0.9))
                                .foregroundColor(.purple)
                                .cornerRadius(12)
                        }
                        .disabled(markedCompleted)
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 40)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Back") {
                    currentStep = 5   // go back to Results
                }
                .foregroundColor(.white)
            }
        }
    }
}

