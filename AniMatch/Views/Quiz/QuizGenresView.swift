//
//  QuizGenresView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct QuizGenresView: View {
    @Binding var quizModel: QuizModel
    @Binding var currentStep: Int
    
    let genres = [
        "Action", "Adventure", "Comedy", "Drama", "Fantasy",
        "Horror", "Mystery", "Romance", "Sci-Fi", "Slice of Life"
    ]
    
    @AppStorage("accentColorHex") private var accentColorHex: String = "#6C4DFF"

    var body: some View {
        ZStack {
            Color.aniBackground.ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 24) {
                
                Text("Select your favorite Genres")
                    .font(.title2.bold())
                    .foregroundColor(Color.aniPrimaryText)
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                    ForEach(genres, id: \.self) { genre in
                        QuizTile(
                            title: genre,
                            isSelected: quizModel.selectedGenres.contains(genre)
                        ) {
                            toggleSelection(for: genre)
                        }
                    }
                }
                
                Spacer()
                
                Button {
                    currentStep = 2
                } label: {
                    Text("Continue")
                        .font(.system(size: 18, weight: .semibold))
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .foregroundColor(.white)
                        .background(Color.aniAccent)
                        .cornerRadius(12)
                }
                .disabled(quizModel.selectedGenres.isEmpty)
                .opacity(quizModel.selectedGenres.isEmpty ? 0.5 : 1)
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
        }
    }
    
    private func toggleSelection(for genre: String) {
        if quizModel.selectedGenres.contains(genre) {
            quizModel.selectedGenres.removeAll { $0 == genre }
        } else {
            quizModel.selectedGenres.append(genre)
        }
    }
}

