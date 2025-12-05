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

    var totalEpisodes: Int?
    var episodesAired: Int?
    var currentEpisode: Int?
    var currentSeason: Int?
    var malScore: Double?
    var popularityRank: Int?

    /// NEW — filled when parsing Jikan’s `aired.from`
    var airYear: Int?

    var progressPercent: Double {
        guard let total = totalEpisodes, total > 0,
              let current = currentEpisode else { return 0 }
        return Double(current) / Double(total)
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

// For previews/mocked models
extension Anime {
    init(
        id: String = UUID().uuidString,
        title: String,
        image: String,
        genres: [String]? = nil,
        themes: [String]? = nil,
        characters: [String]? = nil,
        synopsis: String? = nil,
        totalEpisodes: Int? = nil,
        currentEpisode: Int? = nil
    ) {
        self.id = id
        self.title = title
        self.imageUrl = image
        self.genres = genres
        self.themes = themes
        self.characters = characters
        self.summary = synopsis
        self.totalEpisodes = totalEpisodes
        self.currentEpisode = currentEpisode
        self.addedAt = Date()
    }
}
