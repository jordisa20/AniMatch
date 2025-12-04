//
//  WatchlistModel.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth

class WatchlistModel: ObservableObject {
    @Published var watchlist: [Anime] = []
    @Published var completed: [Anime] = []

    private let db = Firestore.firestore()

    private var userID: String? {
        Auth.auth().currentUser?.uid
    }

    // ---------------------------------------------------------
    // MARK: - SAVE DOCUMENT HELPER
    // ---------------------------------------------------------
    private func save(_ anime: Anime, to collection: String) {
        guard let uid = userID else { return }

        let dict: [String: Any] = [
            "id": anime.id,
            "title": anime.title,
            "imageUrl": anime.imageUrl,
            "genres": anime.genres ?? [],
            "summary": anime.summary ?? "",

            // NEW PROGRESS FIELDS
            "totalEpisodes": anime.totalEpisodes ?? 0,
            "episodesAired": anime.episodesAired ?? 0,
            "currentEpisode": anime.currentEpisode ?? 0,
            "currentSeason": anime.currentSeason ?? 1
        ]

        db.collection("users")
            .document(uid)
            .collection(collection)
            .document(anime.id)
            .setData(dict)
    }

    // ---------------------------------------------------------
    // MARK: - ADD TO WATCHLIST
    // ---------------------------------------------------------
    func addToWatchlist(_ anime: Anime) {
        save(anime, to: "watchlist")
    }

    // ---------------------------------------------------------
    // MARK: - REMOVE FROM WATCHLIST
    // ---------------------------------------------------------
    func removeFromWatchlist(_ anime: Anime) {
        guard let uid = userID else { return }

        db.collection("users")
            .document(uid)
            .collection("watchlist")
            .document(anime.id)
            .delete()
    }

    // ---------------------------------------------------------
    // MARK: - ADD TO COMPLETED
    // ---------------------------------------------------------
    func addToCompleted(_ anime: Anime) {
        guard userID != nil else { return }

        // Remove from watchlist if exists
        if watchlist.contains(anime) {
            removeFromWatchlist(anime)
        }

        // Add local
        if !completed.contains(anime) {
            completed.append(anime)
        }

        // Save to Firestore
        save(anime, to: "completed")
    }
    
    // ---------------------------------------------------------
    // MARK: - CONTINUE WATCHING 
    // ---------------------------------------------------------
    var continueWatching: [Anime] {
        watchlist
            .filter { anime in
                if let current = anime.currentEpisode,
                   let total = anime.totalEpisodes {
                    return current > 0 && current < total
                }
                return false
            }
            .sorted { ($0.currentEpisode ?? 0) > ($1.currentEpisode ?? 0) }
    }
    
    // ---------------------------------------------------------
    // MARK: - UPDATE EPISODE PROGRESS
    // ---------------------------------------------------------
    func updateEpisodeProgress(for anime: Anime, episode: Int) {
        guard userID != nil else { return }

        var updatedAnime = anime
        updatedAnime.currentEpisode = episode

        // Save new version
        save(updatedAnime, to: "watchlist")

        // Update UI
        if let index = watchlist.firstIndex(where: { $0.id == anime.id }) {
            watchlist[index] = updatedAnime
        }
    }


    // ---------------------------------------------------------
    // MARK: - LOAD FROM FIRESTORE
    // ---------------------------------------------------------
    func loadFromFirestore() {
        guard let uid = userID else { return }

        // WATCHLIST LISTENER
        db.collection("users")
            .document(uid)
            .collection("watchlist")
            .addSnapshotListener { snapshot, error in

                guard let docs = snapshot?.documents else { return }

                self.watchlist = docs.compactMap { doc in
                    let data = doc.data()

                    return Anime(
                        id: data["id"] as? String ?? "",
                        title: data["title"] as? String ?? "",
                        imageUrl: data["imageUrl"] as? String ?? "",
                        genres: data["genres"] as? [String],
                        summary: data["summary"] as? String ?? "",

                        totalEpisodes: data["totalEpisodes"] as? Int,
                        episodesAired: data["episodesAired"] as? Int,
                        currentEpisode: data["currentEpisode"] as? Int,
                        currentSeason: data["currentSeason"] as? Int
                    )
                }
            }

        // COMPLETED LISTENER
        db.collection("users")
            .document(uid)
            .collection("completed")
            .addSnapshotListener { snapshot, error in

                guard let docs = snapshot?.documents else { return }

                self.completed = docs.compactMap { doc in
                    let data = doc.data()

                    return Anime(
                        id: data["id"] as? String ?? "",
                        title: data["title"] as? String ?? "",
                        imageUrl: data["imageUrl"] as? String ?? "",
                        genres: data["genres"] as? [String],
                        summary: data["summary"] as? String ?? "",

                        totalEpisodes: data["totalEpisodes"] as? Int,
                        episodesAired: data["episodesAired"] as? Int,
                        currentEpisode: data["currentEpisode"] as? Int,
                        currentSeason: data["currentSeason"] as? Int
                    )
                }
            }
    }
}
