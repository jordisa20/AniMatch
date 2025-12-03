//
//  QuizSummaryView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct QuizSummaryView: View {
    @Binding var quizModel: QuizModel
    @Binding var currentStep: Int
    var onGenerateRecommendations: (() -> Void)?

    var body: some View {
        ZStack {
            Color.aniBackground
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Review your picks")
                        .font(AniFont.title1)
                        .foregroundColor(Color.aniPrimaryText)

                    summarySection(title: "Genres", items: quizModel.selectedGenres)
                    summarySection(title: "Themes", items: quizModel.selectedThemes)
                    summarySection(title: "Characters", items: quizModel.selectedCharacters)

                    Spacer()

                    Button(action: {
                        onGenerateRecommendations?()
                    }) {
                        Text("Generate Recommendations")
                            .bold()
                            .font(AniFont.buttonPrimary)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.aniAccent)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                    .padding(.top, 10)
                }
                .padding()
            }
        }
    }

    @ViewBuilder
    private func summarySection(title: String, items: [String]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(AniFont.title3)
                .foregroundColor(Color.aniPrimaryText)

            if items.isEmpty {
                Text("None selected")
                    .foregroundColor(Color.aniSecondaryText)
            } else {
                ForEach(items, id: \.self) { item in
                    Text("• \(item)")
                        .foregroundColor(Color.aniPrimaryText)
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.15))
        .cornerRadius(12)
    }
}
