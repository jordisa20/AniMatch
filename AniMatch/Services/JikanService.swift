//
//  JikanService.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/4/25.
//

import Foundation

enum JikanEndpoint {
    case topAnime
    case search(query: String, page: Int = 1)
    case anime(id: Int)
    case discoverGenre(genre: Int, page: Int = 1)
    case discoverTheme(theme: Int, page: Int = 1)
    case discoverPopularity(page: Int = 1)

    var url: URL? {
        switch self {
        case .topAnime:
            return URL(string: "https://api.jikan.moe/v4/top/anime")

        case .search(let query, let page):
            let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
            return URL(string: "https://api.jikan.moe/v4/anime?q=\(encoded)&limit=25&page=\(page)")

        case .anime(let id):
            return URL(string: "https://api.jikan.moe/v4/anime/\(id)/full")

        case .discoverGenre(let genre, let page):
            return URL(string: "https://api.jikan.moe/v4/anime?genres=\(genre)&order_by=popularity&limit=25&page=\(page)")

        case .discoverTheme(let theme, let page):
            return URL(string: "https://api.jikan.moe/v4/anime?themes=\(theme)&order_by=popularity&limit=25&page=\(page)")

        case .discoverPopularity(let page):
            return URL(string: "https://api.jikan.moe/v4/anime?order_by=popularity&limit=25&page=\(page)")
        }
    }
}

final class JikanService {

    static let shared = JikanService()
    private init() {}

    func fetch<T: Decodable>(_ endpoint: JikanEndpoint) async throws -> T {
        guard let url = endpoint.url else { throw URLError(.badURL) }
        
        // Debug logging for search queries
        if case .search(let query, _) = endpoint {
            print("🔍 JikanService: Searching for '\(query)' at URL: \(url.absoluteString)")
        }

        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        
        guard http.statusCode == 200 else {
            print("❌ JikanService: HTTP \(http.statusCode) for URL: \(url.absoluteString)")
            throw URLError(.badServerResponse)
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            print("❌ JikanService: Decode error for URL \(url.absoluteString): \(error)")
            throw error
        }
    }

    func searchAnime(query: String, page: Int = 1) async throws -> JikanAnimeResponse {
        return try await fetch(.search(query: query, page: page))
    }

    func fetchDetail(for id: Int) async throws -> JikanAnime {
        let detail: JikanAnimeDetailResponse = try await fetch(.anime(id: id))
        return detail.data
    }
}
