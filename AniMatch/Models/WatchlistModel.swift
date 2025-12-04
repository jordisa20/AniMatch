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
    // MARK: - ADD TO WATCHLIST
    // ---------------------------------------------------------
    func addToWatchlist(_ anime: Anime) {
        guard let uid = userID else { return }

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
    // MARK: - ADD TO COMPLETED (NEW)
    // ---------------------------------------------------------
    func addToCompleted(_ anime: Anime) {
        guard let uid = userID else { return }

        // Remove from watchlist if it exists
        if watchlist.contains(anime) {
            removeFromWatchlist(anime)
        }

        // Add to local completed list
        if !completed.contains(anime) {
            completed.append(anime)
        }

        // Save to Firestore
        do {
            let data = try Firestore.Encoder().encode(anime)

            db.collection("users")
                .document(uid)
                .collection("completed")
                .document(anime.id)
                .setData(data)

        } catch {
            print("Failed encoding anime for completed list: \(error)")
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
