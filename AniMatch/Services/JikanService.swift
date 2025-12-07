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
    
    // Rate limiting: Jikan allows 3 requests/second, so we use 400ms delay
    private static let requestDelay: TimeInterval = 0.4
    private static var lastRequestTime: Date = Date.distantPast
    
    // Retry configuration for 429 errors
    private static let maxRetries = 3
    private static let baseRetryDelay: TimeInterval = 2.0

    func fetch<T: Decodable>(_ endpoint: JikanEndpoint) async throws -> T {
        guard let url = endpoint.url else { throw URLError(.badURL) }
        
        // Debug logging for search queries
        if case .search(let query, _) = endpoint {
            print("🔍 JikanService: Searching for '\(query)' at URL: \(url.absoluteString)")
        }

        // Retry logic for 429 errors (rate limiting applied inside loop)
        for attempt in 0...Self.maxRetries {
            // Apply rate limiting before each attempt (including retries)
            let timeSinceLastRequest = Date().timeIntervalSince(Self.lastRequestTime)
            if timeSinceLastRequest < Self.requestDelay {
                let delay = Self.requestDelay - timeSinceLastRequest
                try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            }
            Self.lastRequestTime = Date()
            
            do {
                let (data, response) = try await URLSession.shared.data(from: url)
                guard let http = response as? HTTPURLResponse else {
                    throw URLError(.badServerResponse)
                }
                
                // Handle rate limiting (429)
                if http.statusCode == 429 {
                    if attempt < Self.maxRetries {
                        let retryDelay = Self.baseRetryDelay * pow(2.0, Double(attempt))
                        print("⏳ Rate limited (429), retrying in \(Int(retryDelay))s... (attempt \(attempt + 1)/\(Self.maxRetries))")
                        try await Task.sleep(nanoseconds: UInt64(retryDelay * 1_000_000_000))
                        continue
                    } else {
                        print("❌ JikanService: HTTP 429 (rate limited) after \(Self.maxRetries) retries for URL: \(url.absoluteString)")
                        throw URLError(.badServerResponse)
                    }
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
            } catch {
                // For non-429 errors, throw immediately
                if attempt < Self.maxRetries {
                    if let nsError = error as NSError?,
                       nsError.domain == NSURLErrorDomain,
                       nsError.code == -1011 {
                        // This might be a 429, retry
                        let retryDelay = Self.baseRetryDelay * pow(2.0, Double(attempt))
                        print("⏳ Request failed, retrying in \(Int(retryDelay))s... (attempt \(attempt + 1)/\(Self.maxRetries))")
                        try await Task.sleep(nanoseconds: UInt64(retryDelay * 1_000_000_000))
                        continue
                    }
                }
                throw error
            }
        }
        
        throw URLError(.badServerResponse)
    }

    func searchAnime(query: String, page: Int = 1) async throws -> JikanAnimeResponse {
        return try await fetch(.search(query: query, page: page))
    }

    func fetchDetail(for id: Int) async throws -> JikanAnime {
        let detail: JikanAnimeDetailResponse = try await fetch(.anime(id: id))
        return detail.data
    }
}
