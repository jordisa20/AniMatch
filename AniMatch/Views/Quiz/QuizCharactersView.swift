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
            Color.aniBackground.ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 24) {
                
                Text("Select your favorite Character Types")
                    .font(.title2.bold())
                    .foregroundColor(Color.aniPrimaryText)
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                    ForEach(characters, id: \.self) { character in
                        QuizTile(
                            title: character,
                            isSelected: quizModel.selectedCharacters.contains(character)
                        ) {
                            toggleSelection(for: character)
                        }
                    }
                }
                
                Spacer()
                
                Button {
                    currentStep = 4
                } label: {
                    Text("Continue")
                        .font(.system(size: 18, weight: .semibold))
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .foregroundColor(.white)
                        .background(Color.aniAccent)
                        .cornerRadius(12)
                }
                .disabled(quizModel.selectedCharacters.isEmpty)
                .opacity(quizModel.selectedCharacters.isEmpty ? 0.5 : 1)
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
        }
    }
    
    private func toggleSelection(for character: String) {
        if quizModel.selectedCharacters.contains(character) {
            quizModel.selectedCharacters.removeAll { $0 == character }
        } else {
            quizModel.selectedCharacters.append(character)
        }
    }
}
