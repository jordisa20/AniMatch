//
//  JikanService.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/4/25.
//

import Foundation

enum JikanEndpoint {
    case topAnime
    case search(query: String)
    case anime(id: Int)

    var url: URL? {
        switch self {
        case .topAnime:
            return URL(string: "https://api.jikan.moe/v4/top/anime")

        case .search(let query):
            let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
            return URL(string: "https://api.jikan.moe/v4/anime?q=\(encoded)&limit=20")

        case .anime(let id):
            return URL(string: "https://api.jikan.moe/v4/anime/\(id)/full")
        }
    }
}

final class JikanService {

    static let shared = JikanService()
    private init() {}

    func fetch<T: Decodable>(_ endpoint: JikanEndpoint) async throws -> T {
        guard let url = endpoint.url else { throw URLError(.badURL) }

        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }

        return try JSONDecoder().decode(T.self, from: data)
    }

    func searchAnime(query: String) async throws -> JikanAnimeResponse {
        return try await fetch(.search(query: query))
    }

    func fetchDetail(for id: Int) async throws -> JikanAnime {
        let detail: JikanAnimeDetailResponse = try await fetch(.anime(id: id))
        return detail.data
    }
}
