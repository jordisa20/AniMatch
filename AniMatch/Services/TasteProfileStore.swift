//
//  TasteProfileStore.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/5/25.
//

import Foundation

/// Simple singleton to persist and read the user's TasteProfile locally.
/// Later, you can sync this with Firestore if you want cross-device taste.
final class TasteProfileStore {

    static let shared = TasteProfileStore()

    private let storageKey = "TasteProfile.v1"

    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private init() {}

    /// Load the current profile, or nil if we have never saved one.
    func load() -> TasteProfile? {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else {
            return nil
        }
        do {
            return try decoder.decode(TasteProfile.self, from: data)
        } catch {
            print("TasteProfileStore decode error:", error)
            return nil
        }
    }

    /// Save the given profile to disk.
    func save(_ profile: TasteProfile) {
        do {
            let data = try encoder.encode(profile)
            UserDefaults.standard.set(data, forKey: storageKey)
        } catch {
            print("TasteProfileStore encode error:", error)
        }
    }

    /// Always returns *some* profile (empty if nothing stored yet).
    func currentProfile() -> TasteProfile {
        load() ?? .empty
    }

    /// Apply new quiz selections into the stored profile and return the updated version.
    @discardableResult
    func applySelections(
        genres: Set<String>,
        themes: Set<String>,
        demographics: Set<String>
    ) -> TasteProfile {
        var profile = load() ?? .empty
        profile.applySelections(genres: genres, themes: themes, demographics: demographics)
        save(profile)
        return profile
    }
}
