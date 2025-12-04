//
//  Anime+Jikan.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/4/25.
//

import Foundation

extension Anime {
    /// Convert a JikanAnime result into your internal Anime model
    static func fromJikan(_ j: JikanAnime) -> Anime {
        return Anime(
            id: String(j.mal_id),
            title: j.title,
            imageUrl: j.posterUrl,
            genres: j.genres?.map { $0.name },
            summary: j.synopsis,
            totalEpisodes: j.episodes,
            episodesAired: j.episodes_aired,
            currentEpisode: 0,
            currentSeason: 1
        )
    }
}
