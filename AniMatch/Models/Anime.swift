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
        synopsis: String? = nil        // old param → summary
    ) {
        self.id = id
        self.title = title
        self.imageUrl = image          // map image → imageUrl
        self.genres = genres
        self.themes = themes
        self.characters = characters
        self.summary = synopsis        // map synopsis → summary
        self.addedAt = Date()
    }
}






