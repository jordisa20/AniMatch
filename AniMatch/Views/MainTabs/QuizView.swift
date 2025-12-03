//
//  QuizView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct QuizView: View {
    @State private var quizModel = QuizModel()
    @State private var currentStep = 1   // 1 = Genres, 2 = Themes, 3 = Characters, 4 = Summary, 5 = Results, 6 = Detail
    @State private var selectedAnime: Anime? = nil

    var body: some View {
        Group {
            switch currentStep {
            case 1:
                QuizGenresView(
                    quizModel: $quizModel,
                    currentStep: $currentStep
                )

            case 2:
                QuizThemesView(
                    quizModel: $quizModel,
                    currentStep: $currentStep
                )

            case 3:
                QuizCharactersView(
                    quizModel: $quizModel,
                    currentStep: $currentStep
                )

            case 4:
                QuizSummaryView(
                    quizModel: $quizModel,
                    currentStep: $currentStep
                ) {
                    // Generate → go to results
                    currentStep = 5
                }

            case 5:
                QuizResultsView(
                    quizModel: $quizModel,
                    currentStep: $currentStep,
                    selectedAnime: $selectedAnime
                )

            case 6:
                if let anime = selectedAnime {
                    // Wrap detail in its own NavigationStack so toolbar/back shows
                    NavigationStack {
                        AnimeDetailView(
                            anime: anime,
                            origin: .quizResults,
                            currentStep: $currentStep
                        )
                    }
                } else {
                    Text("No anime selected")
                }

            default:
                Text("Something went wrong")
            }
        }
    }
}

