//
//  JikanService.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/4/25.
//

import Foundation

// MARK: - Jikan Endpoints (Simplified)
enum JikanEndpoint {
    case topAnime
    case search(query: String)
    case anime(id: Int)

    var url: URL? {
        switch self {
        case .topAnime:
            return URL(string: "https://api.jikan.moe/v4/top/anime")

        case .search(let query):
            let formatted = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
            return URL(string: "https://api.jikan.moe/v4/anime?q=\(formatted)&limit=20")

        case .anime(let id):
            return URL(string: "https://api.jikan.moe/v4/anime/\(id)/full")
        }
    }
}

// MARK: - Jikan Service Singleton
class JikanService {

    static let shared = JikanService()

    private init() {}

    // MARK: - Main Fetch Function
    func fetch<T: Decodable>(_ endpoint: JikanEndpoint) async throws -> T {
        guard let url = endpoint.url else {
            throw URLError(.badURL)
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }

        return try JSONDecoder().decode(T.self, from: data)
    }
    
    func searchAnime(query: String) async throws -> JikanAnimeResponse {
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        let url = URL(string: "https://api.jikan.moe/v4/anime?q=\(encoded)&limit=20")!
        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONDecoder().decode(JikanAnimeResponse.self, from: data)
    }
}

// MARK: - Jikan Models
struct JikanAnimeResponse: Codable {
    let data: [JikanAnime]
}

struct JikanAnimeDetailResponse: Codable {
    let data: JikanAnime
}

struct JikanAired: Codable {
    let from: String?
    let to: String?
}

struct JikanAnime: Codable, Identifiable {

    let mal_id: Int
    let title: String
    let synopsis: String?
    let images: JikanImages?
    let genres: [JikanName]?

    // EPISODES
    let episodes: Int?
    let episodes_aired: Int?

    // NEW: Optional fields (appear in /anime/{id}/full)
    let score: Double?
    let popularity: Int?
    let rank: Int?
    let themes: [JikanName]?
    let demographics: [JikanName]?
    
    let aired: JikanAired?

    var id: Int { mal_id }

    var posterUrl: String {
        images?.jpg.maximum_image_url ??
        images?.jpg.large_image_url ??
        images?.jpg.small_image_url ??
        images?.jpg.image_url ??
        ""
    }
}


struct JikanImages: Codable {
    let jpg: JikanImage
}

struct JikanImage: Codable {
    let image_url: String            // low res
    let small_image_url: String?     // small
    let large_image_url: String?     // high res
    let maximum_image_url: String?   // highest res
}

struct JikanName: Codable {
    let name: String
}

// MARK: - Fetch Anime Detail by MAL ID
extension JikanService {
    func fetchDetail(for id: Int) async throws -> JikanAnime {
        let response: JikanAnimeDetailResponse = try await fetch(.anime(id: id))
        return response.data
    }
}

// MARK: - Search Anime Using Multiple Keywords
extension JikanService {
    func searchAnime(keywords: [String]) async throws -> [JikanAnime] {
        let query = keywords.joined(separator: " ")
        let response: JikanAnimeResponse = try await fetch(.search(query: query))
        return response.data
    }
}
