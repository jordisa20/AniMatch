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
            LinearGradient(colors: [.purple, .black], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Review your picks")
                        .font(.title).bold()
                        .foregroundColor(.white)

                    summarySection(title: "Genres", items: quizModel.selectedGenres)
                    summarySection(title: "Themes", items: quizModel.selectedThemes)
                    summarySection(title: "Characters", items: quizModel.selectedCharacters)

                    Spacer()

                    Button(action: {
                        onGenerateRecommendations?()
                    }) {
                        Text("Generate Recommendations")
                            .bold()
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .foregroundColor(.purple)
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
                .font(.headline)
                .foregroundColor(.white)

            if items.isEmpty {
                Text("None selected")
                    .foregroundColor(.white.opacity(0.6))
            } else {
                ForEach(items, id: \.self) { item in
                    Text("• \(item)")
                        .foregroundColor(.white)
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.15))
        .cornerRadius(12)
    }
}
