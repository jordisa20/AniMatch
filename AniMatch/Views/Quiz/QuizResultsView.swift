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

    // Mock results for now — replace with API later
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
            synopsis: "Yuji Itadori is thrust into the world of curses after swallowing a cursed object."
        ),
        Anime(
            title: "Demon Slayer",
            image: "ds",
            genres: ["Action", "Historical", "Supernatural"],
            synopsis: "Tanjiro trains as a demon slayer after tragedy strikes his family."
        ),
        Anime(
            title: "Tokyo Ghoul",
            image: "tg",
            genres: ["Horror", "Psychological", "Supernatural"],
            synopsis: "Kaneki struggles with humanity and monstrosity after becoming half-ghoul."
        ),
        Anime(
            title: "Naruto",
            image: "naruto",
            genres: ["Action", "Adventure", "Shonen"],
            synopsis: "A boy with a dream to become Hokage must overcome powerful enemies."
        )
    ]

    @AppStorage("accentColorHex") private var accentColorHex: String = "#6C4DFF"

    var body: some View {
        ZStack {
            Color.aniBackground.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 32) {

                // ---------------------------------------------------------
                // MARK: Title
                // ---------------------------------------------------------
                Text("Your Recommendations")
                    .font(.title.bold())
                    .foregroundColor(Color.aniPrimaryText)
                    .padding(.horizontal, 4)

                // ---------------------------------------------------------
                // MARK: Anime Carousel
                // ---------------------------------------------------------
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 20) {
                        ForEach(mockRecommendations) { anime in
                            AnimeCard(anime: anime) {
                                selectedAnime = anime
                                currentStep = 6
                            }
                        }
                    }
                    .padding(.horizontal, 4)
                }

                Spacer()

                // ---------------------------------------------------------
                // MARK: Retake Button
                // ---------------------------------------------------------
                Button {
                    quizModel = QuizModel()
                    currentStep = 1
                } label: {
                    Text("Retake Quiz")
                        .font(.system(size: 18, weight: .semibold))
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .foregroundColor(.white)
                        .background(Color.aniAccent)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 4)

            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
        }
    }
}

#Preview {
    QuizResultsView(
        quizModel: .constant(QuizModel()),
        currentStep: .constant(5),
        selectedAnime: .constant(nil)
    )
}

