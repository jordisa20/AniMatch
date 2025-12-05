//
//  JikanModels.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/5/25.
//

//  FINAL unified model file used for:
//  - JikanService
//  - Anime.fromJikan()
//  - Season deduplication
//  - Movie/OVA filtering
//

import Foundation

// MARK: - TOP-LEVEL RESPONSE
struct JikanAnimeResponse: Codable {
    let data: [JikanAnime]
}

struct JikanAnimeDetailResponse: Codable {
    let data: JikanAnime
}

// MARK: - AIRING DATES
struct JikanAired: Codable {
    let from: String?
    let to: String?
}

// MARK: - IMAGE STRUCTURES
struct JikanImages: Codable {
    let jpg: JikanImage
}

struct JikanImage: Codable {
    let image_url: String
    let small_image_url: String?
    let large_image_url: String?
    let maximum_image_url: String?
}

// MARK: - GENRE / THEME / DEMOGRAPHIC NAMES
struct JikanName: Codable {
    let name: String
}

// MARK: - MAIN MODEL (THE ONE Anime.fromJikan NEEDS)
struct JikanAnime: Codable, Identifiable {

    // --- Identifiers ---
    let mal_id: Int
    var id: Int { mal_id }

    // --- Core Info ---
    let title: String
    let synopsis: String?

    // --- Images ---
    let images: JikanImages?

    // --- Metadata ---
    let type: String?              // TV, Movie, OVA, Special, ONA, etc.
    let episodes: Int?
    let episodes_aired: Int?

    // --- Categories ---
    let genres: [JikanName]?
    let themes: [JikanName]?
    let demographics: [JikanName]?

    // --- Popularity ---
    let score: Double?
    let popularity: Int?
    let rank: Int?

    // --- Air Info ---
    let aired: JikanAired?

    // MARK: - Best Poster URL
    var posterUrl: String {
        images?.jpg.maximum_image_url ??
        images?.jpg.large_image_url ??
        images?.jpg.small_image_url ??
        images?.jpg.image_url ??
        ""
    }
}
