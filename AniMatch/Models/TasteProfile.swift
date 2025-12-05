//
//  TasteProfile.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/5/25.
//

import Foundation

/// Persistent representation of the user's anime taste.
/// Built and refined over time from quiz runs and future signals.
struct TasteProfile: Codable {
    /// How much the user tends to like each genre name (e.g. "Action", "Romance").
    var genreWeights: [String: Double]

    /// How much the user tends to like each theme/trope (e.g. "Isekai", "Time Travel").
    var themeWeights: [String: Double]

    /// How much the user tends to like each demographic (e.g. "Shounen", "Seinen").
    var demographicWeights: [String: Double]

    /// How many times the user has taken the quiz.
    var quizCount: Int

    /// Last time this profile was updated.
    var lastUpdated: Date

    init(
        genreWeights: [String: Double] = [:],
        themeWeights: [String: Double] = [:],
        demographicWeights: [String: Double] = [:],
        quizCount: Int = 0,
        lastUpdated: Date = Date()
    ) {
        self.genreWeights = genreWeights
        self.themeWeights = themeWeights
        self.demographicWeights = demographicWeights
        self.quizCount = quizCount
        self.lastUpdated = lastUpdated
    }

    /// Base empty profile.
    static let empty = TasteProfile()

    /// Apply a new set of quiz selections into the profile, increasing weights.
    mutating func applySelections(
        genres: Set<String>,
        themes: Set<String>,
        demographics: Set<String>
    ) {
        let genreIncrement = 1.0
        let themeIncrement = 1.0
        let demoIncrement  = 0.8   // slightly softer, since it's more general

        for g in genres {
            genreWeights[g, default: 0] += genreIncrement
        }

        for t in themes {
            themeWeights[t, default: 0] += themeIncrement
        }

        for d in demographics {
            demographicWeights[d, default: 0] += demoIncrement
        }

        quizCount += 1
        lastUpdated = Date()
    }

    /// Score how well a given Anime lines up with this profile.
    /// Higher score = better match.
    func score(for anime: Anime) -> Double {
        var score = 0.0

        if let genres = anime.genres {
            for g in genres {
                score += genreWeights[g, default: 0]
            }
        }

        if let themes = anime.themes {
            for t in themes {
                score += themeWeights[t, default: 0]
            }
        }

        // If you later add demographics to Anime, fold them in here too.

        return score
    }

    /// Produce a combined list of top keywords to send to Jikan search.
    /// We'll mix genres, themes, and demographics, then take the first N.
    func topKeywords(limit: Int) -> [String] {
        let topGenres = genreWeights
            .sorted { $0.value > $1.value }
            .map { $0.key }

        let topThemes = themeWeights
            .sorted { $0.value > $1.value }
            .map { $0.key }

        let topDemos = demographicWeights
            .sorted { $0.value > $1.value }
            .map { $0.key }

        let combined = topGenres + topThemes + topDemos
        if combined.isEmpty { return [] }

        return Array(combined.prefix(limit))
    }

    /// Whether this profile has any real data.
    var isEmpty: Bool {
        return genreWeights.isEmpty &&
               themeWeights.isEmpty &&
               demographicWeights.isEmpty &&
               quizCount == 0
    }
}
