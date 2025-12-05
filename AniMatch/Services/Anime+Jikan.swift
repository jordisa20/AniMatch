//
//  Anime+Jikan.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/4/25.
//

import Foundation

extension Anime {

    static func fromJikan(_ j: JikanAnime) -> Anime {

        var anime = Anime(
            id: String(j.mal_id),
            title: j.title,
            imageUrl: j.posterUrl,
            genres: j.genres?.map { $0.name },
            themes: j.themes?.map { $0.name },
            summary: j.synopsis,
            totalEpisodes: j.episodes,
            episodesAired: j.episodes_aired,
            currentEpisode: 0,
            currentSeason: 1
        )

        anime.malScore = j.score
        anime.popularityRank = j.popularity

        // Extract year from `aired.from`
        if let dateString = j.aired?.from,
           let yearStr = dateString.split(separator: "-").first,
           let year = Int(yearStr) {
            anime.airYear = year
        } else {
            anime.airYear = nil
        }

        return anime
    }
}

