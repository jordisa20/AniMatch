//
//  QuizResultsView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct QuizResultsView: View {
    @Binding var quizModel: QuizModel
    @Binding var currentStep: Int
    
    let mockRecommendations: [Anime] = [
        Anime(title: "Attack on Titan", image: "aot"),
        Anime(title: "Jujutsu Kaisen", image: "jjk"),
        Anime(title: "Demon Slayer", image: "ds"),
        Anime(title: "Tokyo Ghoul", image: "tg"),
        Anime(title: "Naruto", image: "naruto")
    ]

    var body: some View {
        ZStack {
            LinearGradient(colors: [.purple, .black], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(alignment: .leading) {
                Text("Your Recommendations")
                    .font(.title).bold()
                    .foregroundColor(.white)
                    .padding(.bottom, 16)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(mockRecommendations) { anime in
                            VStack {
                                Image(anime.image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 110, height: 170)
                                    .cornerRadius(12)
                                    .onTapGesture {
                                        currentStep = 6
                                    }

                                Text(anime.title)
                                    .foregroundColor(.white)
                                    .font(.caption)
                                    .frame(width: 110)
                                    .multilineTextAlignment(.center)
                            }
                        }
                    }
                }
                .padding(.bottom, 40)

                Spacer()

                Button(action: {
                    quizModel = QuizModel()   // reset all selections
                    currentStep = 1           // go back to Genres step
                }) {
                    Text("Retake Quiz")
                        .bold()
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .foregroundColor(.purple)
                        .cornerRadius(12)
                }
            }
            .padding()
        }
    }
}
