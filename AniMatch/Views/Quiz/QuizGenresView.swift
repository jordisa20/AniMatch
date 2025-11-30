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

    var body: some View {
        ZStack {
            LinearGradient(colors: [.purple, .black], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(alignment: .leading) {
                Text("Select your favorite Genres")
                    .font(.title).bold()
                    .foregroundColor(.white)
                    .padding(.bottom, 20)

                LazyVGrid(columns: Array(repeating: .init(.flexible(), spacing: 12), count: 2), spacing: 12) {
                    ForEach(genres, id: \.self) { genre in
                        let isSelected = quizModel.selectedGenres.contains(genre)

                        Text(genre)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(isSelected ? Color.white : Color.white.opacity(0.2))
                            .foregroundColor(isSelected ? .purple : .white)
                            .cornerRadius(12)
                            .onTapGesture {
                                if isSelected {
                                    quizModel.selectedGenres.removeAll { $0 == genre }
                                } else {
                                    quizModel.selectedGenres.append(genre)
                                }
                            }
                    }
                }
                .padding(.bottom, 40)

                Spacer()

                Button(action: {
                    currentStep = 2
                }) {
                    Text("Continue")
                        .bold()
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(quizModel.selectedGenres.isEmpty ? Color.gray : Color.white)
                        .foregroundColor(.purple)
                        .cornerRadius(12)
                }
                .disabled(quizModel.selectedGenres.isEmpty)
            }
            .padding()
        }
    }
}

