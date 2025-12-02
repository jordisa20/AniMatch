//
//  WatchlistModel.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import Foundation

class WatchlistModel: ObservableObject {
    @Published var watchlist: [Anime] = []
    @Published var completed: [Anime] = []
    
    func addToWatchlist(_ anime: Anime) {
        if !watchlist.contains(anime) && !completed.contains(anime) {
            watchlist.append(anime)
        }
    }
    
    func markCompleted(_ anime: Anime) {
        if !completed.contains(anime) {
            completed.append(anime)
        }
        watchlist.removeAll { $0 == anime }
    }
}
