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

    var summary: String?

    var totalEpisodes: Int?
    var episodesAired: Int?
    
    var malScore: Double?
    var popularityRank: Int?
    var airYear: Int?
    
    var currentEpisode: Int?

    var addedAt: Date = Date()

    var progressPercent: Double {
        guard let total = totalEpisodes, total > 0,
              let aired = episodesAired else { return 0 }
        return Double(aired) / Double(total)
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

extension JikanAnime {

    var isMainSeriesSeason1: Bool {
        let lower = title.lowercased()

        // ❌ must NOT contain season numbers
        if lower.contains("season 2") || lower.contains("season 3") ||
           lower.contains("season 4") || lower.contains("season 5") {
            return false
        }

        // ❌ reject non-TV formats
        if type != "TV" { return false }

        // ❌ must be the FIRST season → year must match original release
        if let eps = episodes, eps < 6 {
            return false
        }

        return true
    }

    var seriesKey: String {
        title
            .replacingOccurrences(of: "Season 1", with: "")
            .replacingOccurrences(of: "Season One", with: "")
            .replacingOccurrences(of: "1st Season", with: "")
            .trimmingCharacters(in: .whitespaces)
            .lowercased()
    }
}

func dedupeSeries(_ list: [Anime]) -> [Anime] {
    var seen: Set<String> = []
    var result: [Anime] = []

    for anime in list {
        let key = anime.title
            .replacingOccurrences(of: "Season 1", with: "")
            .lowercased()

        if !seen.contains(key) {
            seen.insert(key)
            result.append(anime)
        }
    }

    return result
}

// MARK: - Mapping from Jikan → Anime (FINAL)
extension Anime {
    static func fromJikan(_ j: JikanAnime) -> Anime {

        // Extract year
        var year: Int? = nil
        if let dateStr = j.aired?.from,
           let yearStr = dateStr.split(separator: "-").first,
           let y = Int(yearStr) {
            year = y
        }

        var anime = Anime(
            id: String(j.mal_id),
            title: j.title,
            imageUrl: j.posterUrl,
            genres: j.genres?.map { $0.name },
            themes: j.themes?.map { $0.name },
            summary: j.synopsis,
            totalEpisodes: j.episodes,
            episodesAired: j.episodes_aired
        )

        anime.malScore = j.score
        anime.popularityRank = j.popularity
        anime.airYear = year

        return anime
    }
}
