//
//  TasteQuizResultDoc.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/5/25.
//


//
//  TasteQuizResultDoc.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/5/25.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore
import FirebaseFirestoreSwift

struct TasteQuizResultDoc: Codable {
    var selectedGenres: [String]
    var selectedThemes: [String]
    var selectedDemographics: [String]
    var likedAnimeTitles: [String]    // we’ll store titles, not full objects, for history
    var recommendations: [Anime]      // full Anime objects for quick “last results” view
    var createdAt: Date
}

/// Firestore helper to store the latest quiz result per user.
final class TasteQuizResultStore {

    static let shared = TasteQuizResultStore()

    private let db = Firestore.firestore()

    private var userID: String? {
        Auth.auth().currentUser?.uid
    }

    /// Save the latest taste quiz run for the current user.
    func saveLastQuiz(
        selectedGenres: [String],
        selectedThemes: [String],
        selectedDemographics: [String],
        likedAnimeTitles: [String],
        recommendations: [Anime]
    ) {
        guard let uid = userID else { return }

        let doc = TasteQuizResultDoc(
            selectedGenres: selectedGenres,
            selectedThemes: selectedThemes,
            selectedDemographics: selectedDemographics,
            likedAnimeTitles: likedAnimeTitles,
            recommendations: recommendations,
            createdAt: Date()
        )

        do {
            try db.collection("users")
                .document(uid)
                .collection("quizResults")
                .document("latestTasteQuiz")
                .setData(from: doc, merge: true)
        } catch {
            print("TasteQuizResultStore save error:", error)
        }
    }

    /// Load the latest taste quiz result, if any.
    func fetchLatestQuiz() async throws -> TasteQuizResultDoc? {
        guard let uid = userID else { return nil }

        return try await withCheckedThrowingContinuation { continuation in
            db.collection("users")
                .document(uid)
                .collection("quizResults")
                .document("latestTasteQuiz")
                .getDocument { snapshot, error in
                    if let error = error {
                        continuation.resume(throwing: error)
                        return
                    }

                    guard let snapshot = snapshot, snapshot.exists else {
                        continuation.resume(returning: nil)
                        return
                    }

                    do {
                        let result = try snapshot.data(as: TasteQuizResultDoc.self)
                        continuation.resume(returning: result)
                    } catch {
                        continuation.resume(throwing: error)
                    }
                }
        }
    }
}
