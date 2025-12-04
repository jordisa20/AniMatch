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
    @Published var watchlist: [Anime] = []      // "Watching"
    @Published var completed: [Anime] = []      // "Completed"

    private var db = Firestore.firestore()

    private var userID: String? {
        Auth.auth().currentUser?.uid
    }

    // ---------------------------------------------------------
    // MARK: - CONTINUE WATCHING (Derived)
    // ---------------------------------------------------------
    var continueWatching: [Anime] {
        watchlist
            .filter { anime in
                guard
                    let current = anime.currentEpisode,
                    let total = anime.totalEpisodes
                else { return false }

                return current > 0 && current < total
            }
            .sorted { ($0.currentEpisode ?? 0) > ($1.currentEpisode ?? 0) }
    }

    // ---------------------------------------------------------
    // MARK: - ADD TO WATCHLIST
    // ---------------------------------------------------------
    func addToWatchlist(_ anime: Anime) {
        guard let uid = userID else { return }
        
        if !watchlist.contains(where: { $0.id == anime.id }) {
                watchlist.append(anime)
            }

        do {
            let data = try Firestore.Encoder().encode(anime)

            db.collection("users")
                .document(uid)
                .collection("watchlist")
                .document(anime.id)
                .setData(data)

        } catch {
            print("Failed encoding anime for watchlist: \(error)")
        }
    }

    // ---------------------------------------------------------
    // MARK: - REMOVE FROM WATCHLIST
    // ---------------------------------------------------------
    func removeFromWatchlist(_ anime: Anime) {
        guard let uid = userID else { return }
        
        // ⭐ INSTANT LOCAL UI UPDATE ⭐
        watchlist.removeAll { $0.id == anime.id }

        db.collection("users")
            .document(uid)
            .collection("watchlist")
            .document(anime.id)
            .delete { error in
                if let error = error {
                    print("Failed removing from watchlist: \(error)")
                }
            }
    }

    // ---------------------------------------------------------
    // MARK: - ADD TO COMPLETED
    // ---------------------------------------------------------
    func addToCompleted(_ anime: Anime) {
        guard let uid = userID else { return }

        // Remove from local watchlist instantly
        watchlist.removeAll { $0.id == anime.id }

        // ⭐ INSTANT LOCAL UI UPDATE ⭐
        if !completed.contains(where: { $0.id == anime.id }) {
            var updated = anime
            if let total = updated.totalEpisodes { updated.currentEpisode = total }
            completed.append(updated)
        }

        // Firestore save
        do {
            var updated = anime
            if let total = updated.totalEpisodes {
                updated.currentEpisode = total
            }
            let data = try Firestore.Encoder().encode(updated)

            db.collection("users")
                .document(uid)
                .collection("completed")
                .document(updated.id)
                .setData(data)

        } catch {
            print("Failed encoding anime for completed list: \(error)")
        }
    }

    // ---------------------------------------------------------
    // MARK: - REMOVE FROM COMPLETED
    // ---------------------------------------------------------
    func removeFromCompleted(_ anime: Anime) {
        guard let uid = userID else { return }

        // Local remove (optional, snapshot will also reflect this)
        completed.removeAll { $0.id == anime.id }

        db.collection("users")
            .document(uid)
            .collection("completed")
            .document(anime.id)
            .delete { error in
                if let error = error {
                    print("Failed removing from completed: \(error)")
                }
            }
    }

    // ---------------------------------------------------------
    // MARK: - UPDATE EPISODE PROGRESS
    // ---------------------------------------------------------
    func updateEpisodeProgress(for anime: Anime, episode: Int) {
        guard let uid = userID else { return }

        let newEpisode = max(0, episode)

        // Update local watchlist
        if let index = watchlist.firstIndex(where: { $0.id == anime.id }) {
            watchlist[index].currentEpisode = newEpisode
        }

        // Update local completed
        if let index = completed.firstIndex(where: { $0.id == anime.id }) {
            completed[index].currentEpisode = newEpisode
        }

        // Decide which collection to update
        let inCompleted = completed.contains(where: { $0.id == anime.id })
        let collection = inCompleted ? "completed" : "watchlist"

        db.collection("users")
            .document(uid)
            .collection(collection)
            .document(anime.id)
            .updateData([
                "currentEpisode": newEpisode
            ]) { error in
                if let error = error {
                    print("Failed updating episode progress: \(error)")
                }
            }
    }

    // ---------------------------------------------------------
    // MARK: - LOAD FROM FIRESTORE (REALTIME)
    // ---------------------------------------------------------
    func loadFromFirestore() {
        guard let uid = userID else { return }

        // WATCHLIST
        db.collection("users")
            .document(uid)
            .collection("watchlist")
            .order(by: "addedAt", descending: false)
            .addSnapshotListener { snapshot, error in

                if let error = error {
                    print("Error loading watchlist: \(error)")
                    return
                }

                self.watchlist = snapshot?.documents.compactMap { doc in
                    try? doc.data(as: Anime.self)
                } ?? []
            }

        // COMPLETED
        db.collection("users")
            .document(uid)
            .collection("completed")
            .order(by: "addedAt", descending: false)
            .addSnapshotListener { snapshot, error in

                if let error = error {
                    print("Error loading completed list: \(error)")
                    return
                }

                self.completed = snapshot?.documents.compactMap { doc in
                    try? doc.data(as: Anime.self)
                } ?? []
            }
    }
}
