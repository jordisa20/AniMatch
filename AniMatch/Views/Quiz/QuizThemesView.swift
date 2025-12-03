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
            Color.aniBackground.ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 24) {
                
                Text("Select your favorite Themes")
                    .font(.title2.bold())
                    .foregroundColor(Color.aniPrimaryText)
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                    ForEach(themes, id: \.self) { theme in
                        QuizTile(
                            title: theme,
                            isSelected: quizModel.selectedThemes.contains(theme)
                        ) {
                            toggleSelection(for: theme)
                        }
                    }
                }
                
                Spacer()
                
                Button {
                    currentStep = 3
                } label: {
                    Text("Continue")
                        .font(.system(size: 18, weight: .semibold))
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .foregroundColor(.white)
                        .background(Color.aniAccent)
                        .cornerRadius(12)
                }
                .disabled(quizModel.selectedThemes.isEmpty)
                .opacity(quizModel.selectedThemes.isEmpty ? 0.5 : 1)
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
        }
    }
    
    private func toggleSelection(for theme: String) {
        if quizModel.selectedThemes.contains(theme) {
            quizModel.selectedThemes.removeAll { $0 == theme }
        } else {
            quizModel.selectedThemes.append(theme)
        }
    }
}
