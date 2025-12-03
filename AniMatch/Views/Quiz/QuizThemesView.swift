//
//  QuizThemesView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct QuizThemesView: View {
    @Binding var quizModel: QuizModel
    @Binding var currentStep: Int

    let themes = [
        "Friendship", "Betrayal", "Revenge", "Redemption", "Adventure",
        "Survival", "Coming of Age", "Hero's Journey", "War", "Comedy"
    ]

    var body: some View {
        ZStack {
            Color.aniBackground
                .ignoresSafeArea()

            VStack(alignment: .leading) {
                Text("Select your favorite Themes")
                    .font(AniFont.title2)
                    .foregroundColor(Color.aniPrimaryText)
                    .padding(.bottom, 20)

                LazyVGrid(columns: Array(repeating: .init(.flexible(), spacing: 12), count: 2), spacing: 12) {
                    ForEach(themes, id: \.self) { theme in
                        let isSelected = quizModel.selectedThemes.contains(theme)

                        Text(theme)
                            .padding()
                            .font(AniFont.body)
                            .frame(maxWidth: .infinity)
                            .background(
                                isSelected
                                ? Color.aniAccent
                                : Color.aniBackground.opacity(0.15)
                            )
                            .foregroundColor(
                                isSelected
                                ? .white
                                : Color.aniPrimaryText
                            )
                            .cornerRadius(12)
                            .onTapGesture {
                                if isSelected {
                                    quizModel.selectedThemes.removeAll { $0 == theme }
                                } else {
                                    quizModel.selectedThemes.append(theme)
                                }
                            }
                    }
                }
                .padding(.bottom, 40)

                Spacer()

                Button(action: {
                    currentStep = 3
                }) {
                    Text("Continue")
                        .bold()
                        .font(AniFont.buttonPrimary)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            quizModel.selectedThemes.isEmpty
                            ? Color.gray.opacity(0.4)
                            : Color.aniAccent
                        )
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                .disabled(quizModel.selectedThemes.isEmpty)
            }
            .padding()
        }
    }
}
