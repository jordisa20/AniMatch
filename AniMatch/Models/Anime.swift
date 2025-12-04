//
//  Anime.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import Foundation
import FirebaseFirestore

struct Anime: Identifiable, Codable, Hashable {
    var id: String
    var title: String
    var imageUrl: String
    var genres: [String]?
    var themes: [String]?
    var characters: [String]?
    var summary: String?
    var addedAt: Date = Date()
    
    // PROGRESS SYSTEM
    var totalEpisodes: Int?          // from Jikan
    var episodesAired: Int?          // from Jikan
    var currentEpisode: Int?         // USER tracked progress
    var currentSeason: Int?          // optional but nice to have
    var malScore: Double?            // 0–10 rating from Jikan
    var popularityRank: Int?         // lower = more popular
    
    // MARK: - Computed progress %
    var progressPercent: Double {
        guard let total = totalEpisodes, total > 0,
              let current = currentEpisode else { return 0 }
        return Double(current) / Double(total)
    }

    // HASH
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

// -------------------------------------------------------------
// MARK: - Convenience Initializer (Fixes ALL mock data errors)
// -------------------------------------------------------------
extension Anime {
    init(
        id: String = UUID().uuidString,
        title: String,
        image: String,                 // old param → imageUrl
        genres: [String]? = nil,
        themes: [String]? = nil,
        characters: [String]? = nil,
        synopsis: String? = nil,        // old param → summary
        totalEpisodes: Int? = nil,
        currentEpisode: Int? = nil
    ) {
        self.id = id
        self.title = title
        self.imageUrl = image          // map image → imageUrl
        self.genres = genres
        self.themes = themes
        self.characters = characters
        self.summary = synopsis        // map synopsis → summary
        self.totalEpisodes = totalEpisodes
        self.currentEpisode = currentEpisode
        self.addedAt = Date()
    }
}






