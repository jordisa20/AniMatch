//
//  QuizCharactersView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct QuizCharactersView: View {
    @Binding var quizModel: QuizModel
    @Binding var currentStep: Int

    let characters = [
        "Stoic MC", "Energetic MC", "Villain MC", "Anti-Hero",
        "Tsundere", "Soft Girl", "Chaotic Friend", "Strategist",
        "Comic Relief", "Protector", "Lone Wolf", "Mentor"
    ]

    var body: some View {
        ZStack {
            Color.aniBackground
                .ignoresSafeArea()

            VStack(alignment: .leading) {
                Text("Select your favorite character types")
                    .font(AniFont.title2)
                    .foregroundColor(Color.aniPrimaryText)
                    .padding(.bottom, 20)

                LazyVGrid(columns: Array(repeating: .init(.flexible(), spacing: 12), count: 2), spacing: 12) {
                    ForEach(characters, id: \.self) { character in
                        let isSelected = quizModel.selectedCharacters.contains(character)

                        Text(character)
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
                                    quizModel.selectedCharacters.removeAll { $0 == character }
                                } else {
                                    quizModel.selectedCharacters.append(character)
                                }
                            }
                    }
                }
                .padding(.bottom, 40)

                Spacer()

                Button(action: {
                    currentStep = 4
                }) {
                    Text("Continue")
                        .bold()
                        .font(AniFont.buttonPrimary)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            quizModel.selectedCharacters.isEmpty
                            ? Color.gray.opacity(0.4)
                            : Color.aniAccent
                        )
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                .disabled(quizModel.selectedCharacters.isEmpty)

            }
            .padding()
        }
    }
}
