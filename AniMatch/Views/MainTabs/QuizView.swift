//
//  QuizView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct QuizView: View {
    @State private var quizModel = QuizModel()
    @State private var currentStep = 1   // 1 = Genres

    var body: some View {
        switch currentStep {
        case 1:
            QuizGenresView(quizModel: $quizModel, currentStep: $currentStep)
        case 2:
            QuizThemesView(quizModel: $quizModel, currentStep: $currentStep)
        case 3:
            QuizCharactersView(quizModel: $quizModel, currentStep: $currentStep)
        case 4:
            QuizSummaryView(
                quizModel: $quizModel,
                currentStep: $currentStep,
                onGenerateRecommendations: {
                    currentStep = 5
                }
            )
        case 5:
            QuizResultsView(quizModel: $quizModel, currentStep: $currentStep)
        default:
            Text("Error — invalid quiz step")
        }
    }
}

