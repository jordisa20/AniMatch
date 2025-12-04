//
//  TropeQuizResultDoc.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/4/25.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore

struct TropeQuizResultDoc: Codable {
    var tropes: [String]
    var recommendations: [Anime]
    var createdAt: Date
}

final class QuizResultStore {
    static let shared = QuizResultStore()

    private let db = Firestore.firestore()

    private var userID: String? {
        Auth.auth().currentUser?.uid
    }

    // Save latest quiz result for user
    func saveLastQuiz(tropes: [String], recommendations: [Anime]) {
        guard let uid = userID else { return }

        let doc = TropeQuizResultDoc(
            tropes: tropes,
            recommendations: recommendations,
            createdAt: Date()
        )

        do {
            try db.collection("users")
                .document(uid)
                .collection("quizResults")
                .document("latest")
                .setData(from: doc, merge: true)
        } catch {
            print("Failed to save quiz result:", error)
        }
    }

    // Async fetch of latest quiz result
    func fetchLatestQuiz() async throws -> TropeQuizResultDoc? {
        guard let uid = userID else { return nil }

        return try await withCheckedThrowingContinuation { continuation in
            db.collection("users")
                .document(uid)
                .collection("quizResults")
                .document("latest")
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
                        let result = try snapshot.data(as: TropeQuizResultDoc.self)
                        continuation.resume(returning: result)
                    } catch {
                        continuation.resume(throwing: error)
                    }
                }
        }
    }
}
