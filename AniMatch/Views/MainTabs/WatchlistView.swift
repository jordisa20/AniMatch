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
                LinearGradient(
                    colors: [Color("GradientTop"), Color("GradientBottom")],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 30) {

                        // WATCHLIST
                        if !watchlistModel.watchlist.isEmpty {
//                            Text("Watchlist")
//                                .font(.title2.bold())
//                                .foregroundColor(.white)
//                                .padding(.horizontal, 8)
                        
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 14) {
                                    ForEach(watchlistModel.watchlist) { anime in
                                        VStack {
                                            Image(anime.image)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 110, height: 170)
                                                .cornerRadius(10)
                                                .onTapGesture { selectedAnime = anime }

                                            Text(anime.title)
                                                .foregroundColor(.white)
                                                .font(.caption)
                                                .frame(width: 110)
                                                .multilineTextAlignment(.center)
                                        }
                                    }
                                }
                                .padding(.horizontal, 8)
                            }
                        }

                        // COMPLETED SECTION
                        if !watchlistModel.completed.isEmpty {
                            Text("Completed")
                                .font(.title2.bold())
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 14) {
                                    ForEach(watchlistModel.completed) { anime in
                                        VStack {
                                            Image(anime.image)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 110, height: 170)
                                                .cornerRadius(10)
                                                .onTapGesture { selectedAnime = anime }

                                            Text(anime.title)
                                                .foregroundColor(.white)
                                                .font(.caption)
                                                .frame(width: 110)
                                                .multilineTextAlignment(.center)
                                        }
                                    }
                                }
                                .padding(.horizontal, 8)
                            }
                        }

                        // FINAL EMPTY STATE (only when BOTH are empty)
                        if watchlistModel.watchlist.isEmpty && watchlistModel.completed.isEmpty {
                            VStack(spacing: 12) {
                                Text("Nothing here yet")
                                    .font(.title2.bold())
                                    .foregroundColor(.white)

                                Text("Add anime from the Results or Home screen")
                                    .foregroundColor(.white.opacity(0.75))
                                    .font(.callout)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 120)
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Watchlist")
            .foregroundColor(.white)
            .navigationDestination(item: $selectedAnime) { anime in
                AnimeDetailView(
                    anime: anime,
                    origin: .watchlist,
                    currentStep: .constant(0)
                )
            }
        }
        
    }
}
