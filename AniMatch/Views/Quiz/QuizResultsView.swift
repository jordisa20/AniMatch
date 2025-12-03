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
    @Binding var selectedAnime: Anime?
    
    let mockRecommendations: [Anime] = [
        Anime(
            title: "Attack on Titan",
            image: "aot",
            genres: ["Action", "Thriller", "Dark Fantasy"],
            synopsis: "After Titans breach the walls, Eren and his friends join the Scouts to fight back."
        ),
        Anime(
            title: "Jujutsu Kaisen",
            image: "jjk",
            genres: ["Action", "Supernatural", "Shonen"],
            synopsis: "Yuji Itadori swallows a cursed object and is thrown into the world of Jujutsu Sorcerers."
        ),
        Anime(
            title: "Demon Slayer",
            image: "ds",
            genres: ["Action", "Historical", "Supernatural"],
            synopsis: "Tanjiro becomes a Demon Slayer after his family is slaughtered and his sister is turned into a demon."
        ),
        Anime(
            title: "Tokyo Ghoul",
            image: "tg",
            genres: ["Horror", "Psychological", "Supernatural"],
            synopsis: "College student Kaneki becomes half-ghoul and must survive in a hostile world."
        ),
        Anime(
            title: "Naruto",
            image: "naruto",
            genres: ["Action", "Adventure", "Shonen"],
            synopsis: "Naruto Uzumaki dreams of becoming Hokage while dealing with a dangerous power inside him."
        )
    ]

    var body: some View {
        ZStack {
            Color.aniBackground
                .ignoresSafeArea()

            VStack(alignment: .leading) {
                Text("Your Recommendations")
                    .font(AniFont.title1)
                    .foregroundColor(Color.aniPrimaryText)
                    .padding(.bottom, 16)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(mockRecommendations) { anime in
                            AnimeCard(anime: anime) {
                                selectedAnime = anime
                                currentStep = 6
                            }
                        }
                    }
                }
                .padding(.bottom, 40)

                Spacer()

                Button(action: {
                    quizModel = QuizModel()   // reset all selections
                    currentStep = 1           // back to genres
                }) {
                    Text("Retake Quiz")
                        .bold()
                        .font(AniFont.buttonPrimary)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.aniAccent)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
            }
            .padding()
        }
    }
}
