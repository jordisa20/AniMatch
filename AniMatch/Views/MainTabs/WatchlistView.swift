//
//  WatchlistView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct WatchlistView: View {
    @EnvironmentObject var watchlistModel: WatchlistModel
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [.purple, .black], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 26) {
                        
                        // Watchlist
                        if watchlistModel.watchlist.isEmpty {
                            Text("Nothing in your Watchlist yet")
                                .foregroundColor(.white.opacity(0.7))
                                .padding(.top, 60)
                        } else {
                            Text("Watchlist")
                                .font(.title.bold())
                                .foregroundColor(.white)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 14) {
                                    ForEach(watchlistModel.watchlist) { anime in
                                        Image(anime.image)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 110, height: 170)
                                            .cornerRadius(10)
                                    }
                                }
                            }
                        }
                        
                        // Completed
                        if !watchlistModel.completed.isEmpty {
                            Text("Completed")
                                .font(.title.bold())
                                .foregroundColor(.white)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 14) {
                                    ForEach(watchlistModel.completed) { anime in
                                        Image(anime.image)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 110, height: 170)
                                            .cornerRadius(10)
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Watchlist")
            .foregroundColor(.white)
        }
    }
}

