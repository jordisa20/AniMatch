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
            LinearGradient(colors: [.purple, .black], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(alignment: .leading) {
                Text("Select your favorite character types")
                    .font(.title).bold()
                    .foregroundColor(.white)
                    .padding(.bottom, 20)

                LazyVGrid(columns: Array(repeating: .init(.flexible(), spacing: 12), count: 2), spacing: 12) {
                    ForEach(characters, id: \.self) { character in
                        let isSelected = quizModel.selectedCharacters.contains(character)

                        Text(character)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(isSelected ? Color.white : Color.white.opacity(0.2))
                            .foregroundColor(isSelected ? .purple : .white)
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
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(quizModel.selectedCharacters.isEmpty ? Color.gray : Color.white)
                        .foregroundColor(.purple)
                        .cornerRadius(12)
                }
                .disabled(quizModel.selectedCharacters.isEmpty)
            }
            .padding()
        }
    }
}
