//
//  RecommendationEngine.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/7/25.
//

import Foundation

/// Advanced recommendation engine with filtering, variety, and intelligent scoring
struct RecommendationEngine {
    
    // MARK: - Genre/Theme to ID Mapping
    static let genreMap: [String: Int] = [
        "Action": 1,
        "Adventure": 2,
        "Comedy": 4,
        "Drama": 8,
        "Fantasy": 10,
        "Horror": 14,
        "Mystery": 7,
        "Romance": 22,
        "Sci-Fi": 24,
        "Slice of Life": 36,
        "Sports": 30,
        "Supernatural": 37,
        "Psychological": 40,
        "Thriller": 41,
        "Suspense": 41,
        "Shounen": 27,
        "Seinen": 42,
        "Shoujo": 25,
        "Josei": 43,
        "Ecchi": 9,
        "Harem": 35,
        "Mecha": 18,
        "Super Power": 31,
        "Magic": 16,
        "Martial Arts": 17
    ]
    
    static let themeMap: [String: Int] = [
        "Isekai": 62,
        "Time Travel": 75,
        "Reincarnation": 62,
        "School": 38,
        "Military": 38,
        "Super Power": 31,
        "Magic": 16,
        "Martial Arts": 17,
        "Music": 19,
        "Parody": 20,
        "Samurai": 21,
        "Space": 29,
        "Vampire": 32,
        "Workplace": 48,
        "Gore": 58,
        "Survival": 76,
        "Team Sports": 77,
        "Racing": 78,
        "Strategy Game": 79,
        "Video Game": 80
    ]
    
    // MARK: - Kids Content Filter
    static let kidsGenres: Set<String> = ["Kids"]
    static let kidsThemes: Set<String> = ["Cute Boys Doing Cute Things", "Cute Girls Doing Cute Things"]
    
    // MARK: - Recommendation Generation
    static func generateRecommendations(
        selectedAnime: [Anime],
        selectedGenres: Set<String>,
        selectedThemes: Set<String>
    ) async -> [Anime] {
        
        // Create temporary profile based ONLY on current selection
        var currentProfile = TasteProfile.empty
        currentProfile.applySelections(genres: selectedGenres, themes: selectedThemes, demographics: [])
        
        let selectedIDs = Set(selectedAnime.map { $0.id })
        var allResults: [Anime] = []
        var seenIDs: Set<String> = []
        
        // 1. Fetch from genre-based endpoints (multiple genres, multiple pages)
        let genreIDs = selectedGenres.compactMap { genreMap[$0] }
        for genreID in genreIDs.prefix(5) {
            for page in 1...3 {
                do {
                    let response: JikanAnimeResponse = try await JikanService.shared.fetch(.discoverGenre(genre: genreID, page: page))
                    for anime in response.data.map({ Anime.fromJikan($0) }) {
                        if !seenIDs.contains(anime.id) && !selectedIDs.contains(anime.id) {
                            if shouldInclude(anime) {
                                allResults.append(anime)
                                seenIDs.insert(anime.id)
                            }
                        }
                    }
                } catch {
                    print("Error fetching genre \(genreID) page \(page): \(error)")
                }
            }
        }
        
        // 2. Fetch from theme-based endpoints
        let themeIDs = selectedThemes.compactMap { themeMap[$0] }
        for themeID in themeIDs.prefix(4) {
            for page in 1...2 {
                do {
                    let response: JikanAnimeResponse = try await JikanService.shared.fetch(.discoverTheme(theme: themeID, page: page))
                    for anime in response.data.map({ Anime.fromJikan($0) }) {
                        if !seenIDs.contains(anime.id) && !selectedIDs.contains(anime.id) {
                            if shouldInclude(anime) {
                                allResults.append(anime)
                                seenIDs.insert(anime.id)
                            }
                        }
                    }
                } catch {
                    print("Error fetching theme \(themeID) page \(page): \(error)")
                }
            }
        }
        
        // 3. Multiple search queries based on genre/theme combinations
        let searchQueries = buildSearchQueries(genres: selectedGenres, themes: selectedThemes)
        for query in searchQueries.prefix(5) {
            for page in 1...2 {
                do {
                    let response = try await JikanService.shared.searchAnime(query: query, page: page)
                    for anime in response.data.map({ Anime.fromJikan($0) }) {
                        if !seenIDs.contains(anime.id) && !selectedIDs.contains(anime.id) {
                            if shouldInclude(anime) {
                                allResults.append(anime)
                                seenIDs.insert(anime.id)
                            }
                        }
                    }
                } catch {
                    print("Error searching '\(query)' page \(page): \(error)")
                }
            }
        }
        
        // 4. Score and filter all results
        let scored = allResults.map { anime -> (Anime, Double) in
            return (anime, calculateScore(anime: anime, profile: currentProfile, selectedIDs: selectedIDs))
        }
        .filter { $0.1 > 0 } // Only keep anime with positive score
        
        // Filter out *really* old and unpopular stuff (proven filter from old view)
        let filtered = scored.filter { item in
            let year = item.0.airYear ?? 0
            let pop = item.0.popularityRank ?? 9999
            return year >= 2010 || pop <= 1500
        }
        .sorted { $0.1 > $1.1 } // Sort by score descending
        
        // 5. Ensure variety - limit per genre/theme
        let diversified = diversifyResults(scored: filtered, limit: 40)
        
        return diversified
    }
    
    // MARK: - Filtering
    private static func shouldInclude(_ anime: Anime) -> Bool {
        // Filter out kids content
        if let genres = anime.genres {
            for genre in genres {
                if kidsGenres.contains(genre) {
                    return false
                }
            }
        }
        
        if let themes = anime.themes {
            for theme in themes {
                if kidsThemes.contains(theme) {
                    return false
                }
            }
        }
        
        // Filter out very old anime (pre-2010) unless highly rated
        if let year = anime.airYear {
            if year < 2010 {
                if let score = anime.malScore, score < 8.0 {
                    return false
                }
            }
        }
        
        // Prefer TV series over movies/OVAs
        // (This is handled in the scoring)
        
        return true
    }
    
    // MARK: - Scoring (using proven formula from old working version)
    private static func calculateScore(
        anime: Anime,
        profile: TasteProfile,
        selectedIDs: Set<String>
    ) -> Double {
        // Penalty for already selected (shouldn't happen but just in case)
        if selectedIDs.contains(anime.id) {
            return -1000.0
        }
        
        // 1. Taste match (base score from profile)
        let tasteScore = profile.score(for: anime)
        
        // 2. Recency boost (proven formula from old view)
        let currentYear = Calendar.current.component(.year, from: Date())
        let year = anime.airYear ?? 0
        let recencyBoost: Double
        if year >= currentYear - 1 {
            recencyBoost = 2.0       // last 1–2 years
        } else if year >= currentYear - 3 {
            recencyBoost = 1.2       // 2–3 years ago
        } else if year >= 2015 {
            recencyBoost = 0.5       // modern-ish
        } else {
            recencyBoost = 0.0
        }
        
        // 3. Popularity boost (proven formula from old view)
        let popularityRank = anime.popularityRank ?? 9999
        let popularityBoost = max(0, 2000 - Double(popularityRank)) / 2000.0
        
        // Total score
        return tasteScore + recencyBoost + popularityBoost
    }
    
    // MARK: - Variety/Diversification
    private static func diversifyResults(scored: [(Anime, Double)], limit: Int) -> [Anime] {
        var result: [Anime] = []
        var genreCounts: [String: Int] = [:]
        var themeCounts: [String: Int] = [:]
        let maxPerGenre = 5
        let maxPerTheme = 4
        
        for (anime, _) in scored {
            // Check if we've hit limits for this anime's genres/themes
            var canAdd = true
            
            if let genres = anime.genres {
                for genre in genres {
                    if genreCounts[genre, default: 0] >= maxPerGenre {
                        canAdd = false
                        break
                    }
                }
            }
            
            if canAdd, let themes = anime.themes {
                for theme in themes {
                    if themeCounts[theme, default: 0] >= maxPerTheme {
                        canAdd = false
                        break
                    }
                }
            }
            
            if canAdd && result.count < limit {
                result.append(anime)
                
                // Update counts
                if let genres = anime.genres {
                    for genre in genres {
                        genreCounts[genre, default: 0] += 1
                    }
                }
                
                if let themes = anime.themes {
                    for theme in themes {
                        themeCounts[theme, default: 0] += 1
                    }
                }
            }
        }
        
        // If we still need more results, add from remaining scored list
        if result.count < limit {
            let remaining = scored.filter { item in
                !result.contains { $0.id == item.0.id }
            }
            let additional = remaining.prefix(limit - result.count).map { $0.0 }
            result.append(contentsOf: additional)
        }
        
        return result
    }
    
    // MARK: - Search Query Building
    private static func buildSearchQueries(genres: Set<String>, themes: Set<String>) -> [String] {
        var queries: [String] = []
        
        // Individual genre queries
        for genre in genres.prefix(3) {
            queries.append(genre)
        }
        
        // Individual theme queries
        for theme in themes.prefix(2) {
            queries.append(theme)
        }
        
        // Genre combinations
        let genreArray = Array(genres)
        if genreArray.count >= 2 {
            queries.append("\(genreArray[0]) \(genreArray[1])")
        }
        
        // Theme + Genre combinations
        if let firstTheme = themes.first, let firstGenre = genres.first {
            queries.append("\(firstTheme) \(firstGenre)")
        }
        
        return queries
    }
}

