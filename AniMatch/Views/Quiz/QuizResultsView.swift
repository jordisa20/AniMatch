//
//  QuizResultsView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct QuizResultsView: View {
    @Binding var quizModel: QuizModel
    @Binding var currentStep: Int
    @Binding var selectedAnime: Anime?

    @State private var recommendations: [Anime] = []
    @State private var isLoading = true
    @State private var errorMessage: String? = nil

    @AppStorage("accentColorHex") private var accentColorHex: String = "#6C4DFF"

    var body: some View {
        ZStack {
            Color.aniBackground.ignoresSafeArea()

            if isLoading {
                ProgressView("Generating recommendations…")
                    .foregroundColor(Color.aniPrimaryText)
            } else if let error = errorMessage {
                VStack(spacing: 12) {
                    Text("Error")
                        .font(.title.bold())
                        .foregroundColor(.red)
                    Text(error)
                        .foregroundColor(Color.aniSecondaryText)
                        .multilineTextAlignment(.center)
                }
                .padding()
            } else if recommendations.isEmpty {
                VStack(spacing: 16) {
                    Text("No Results Found")
                        .font(.title2.bold())
                        .foregroundColor(Color.aniPrimaryText)

                    Text("Try selecting more genres or themes.")
                        .foregroundColor(Color.aniSecondaryText)
                        .multilineTextAlignment(.center)

                    Button("Retake Quiz") {
                        quizModel = QuizModel()
                        currentStep = 1
                    }
                    .padding()
                    .background(Color.aniAccent)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
            } else {
                VStack(alignment: .leading, spacing: 32) {
                    Text("Your Recommendations")
                        .font(.title.bold())
                        .foregroundColor(Color.aniPrimaryText)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 20) {
                            ForEach(recommendations) { anime in
                                AnimeCard(anime: anime) {
                                    selectedAnime = anime
                                    currentStep = 6
                                }
                            }
                        }
                    }

                    Spacer()

                    Button("Retake Quiz") {
                        quizModel = QuizModel()
                        currentStep = 1
                    }
                    .font(.system(size: 18, weight: .semibold))
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .foregroundColor(.white)
                    .background(Color.aniAccent)
                    .cornerRadius(12)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
            }
        }
        .task {
            await loadRecommendations()
        }
    }

    // MARK: - Load Recommendations from Jikan
    private func loadRecommendations() async {
        isLoading = true
        errorMessage = nil

        // Build search query from quiz selections
        let keywords =
            quizModel.selectedGenres +
            quizModel.selectedThemes +
            quizModel.selectedCharacters

        if keywords.isEmpty {
            errorMessage = "No quiz selections found."
            isLoading = false
            return
        }

        do {
            let results = try await JikanService.shared.searchAnime(keywords: keywords)
            let converted = results.map { Anime.fromJikan($0) }

            // Limit to first 20 results for UI
            recommendations = Array(converted.prefix(20))
            isLoading = false

        } catch {
            errorMessage = "Failed to load recommendations.\n\(error.localizedDescription)"
            isLoading = false
        }
    }
}

#Preview {
    QuizResultsView(
        quizModel: .constant(QuizModel(
            selectedGenres: ["Action"],
            selectedThemes: ["Revenge"],
            selectedCharacters: ["Anti-Hero"]
        )),
        currentStep: .constant(5),
        selectedAnime: .constant(nil)
    )
}


