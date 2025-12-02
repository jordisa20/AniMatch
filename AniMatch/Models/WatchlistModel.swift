//
//  WatchlistModel.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import Foundation

class WatchlistModel: ObservableObject {
    @Published var watchlist: [Anime] = []   // “Watching”
    @Published var completed: [Anime] = []   // “Completed”
    
    func addToWatchlist(_ anime: Anime) {
        // Only add if not already present
        if !watchlist.contains(anime) && !completed.contains(anime) {
            watchlist.append(anime)
        }
    }
    
    func markCompleted(_ anime: Anime) {
        // Remove from watchlist if present
        if let index = watchlist.firstIndex(of: anime) {
            watchlist.remove(at: index)
        }
        // Add to completed if not already there
        if !completed.contains(anime) {
            completed.append(anime)
        }
    }
}


