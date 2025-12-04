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

    // Adaptive layout for chips so they wrap nicely
    private let chipColumns: [GridItem] = [
        GridItem(.adaptive(minimum: 90), spacing: 8)
    ]

    var body: some View {
        ZStack {
            Color.aniBackground
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 28) {

                    // Title
                    Text("Review Your Picks")
                        .font(.title.bold())
                        .foregroundColor(Color.aniPrimaryText)
                        .padding(.horizontal, 4)

                    // Sections
                    summarySection(
                        title: "Genres",
                        items: quizModel.selectedGenres
                    )

                    summarySection(
                        title: "Themes",
                        items: quizModel.selectedThemes
                    )

                    summarySection(
                        title: "Characters",
                        items: quizModel.selectedCharacters
                    )

                    // Generate button
                    Button(action: {
                        onGenerateRecommendations?()
                    }) {
                        Text("Generate Recommendations")
                            .font(.system(size: 18, weight: .semibold))
                            .frame(maxWidth: .infinity, minHeight: 50)
                            .foregroundColor(.white)
                            .background(Color.aniAccent)
                            .cornerRadius(12)
                    }
                    .padding(.top, 10)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 24)
            }
        }
    }

    // MARK: - Section Builder

    @ViewBuilder
    private func summarySection(title: String, items: [String]) -> some View {
        VStack(alignment: .leading, spacing: 12) {

            // Title ABOVE the card
            Text(title)
                .font(AniFont.title3)
                .foregroundColor(Color.aniPrimaryText)
                .padding(.horizontal, 4)

            // Card WITH chips inside
            VStack(alignment: .leading, spacing: 8) {
                if items.isEmpty {
                    Text("None selected")
                        .foregroundColor(Color.aniSecondaryText)
                } else {
                    LazyVGrid(
                        columns: chipColumns,
                        alignment: .leading,
                        spacing: 8
                    ) {
                        ForEach(items, id: \.self) { item in
                            SummaryChip(text: item)
                        }
                    }
                }
            }
            .padding(16)
            .background(Color.aniCardBackground)
            .cornerRadius(16)
        }
    }
}

#Preview {
    QuizSummaryView(
        quizModel: .constant(
            QuizModel(
                selectedGenres: ["Action", "Comedy", "Fantasy"],
                selectedThemes: ["Friendship", "Revenge"],
                selectedCharacters: ["Tsundere", "Soft Girl"]
            )
        ),
        currentStep: .constant(4),
        onGenerateRecommendations: {}
    )
}
