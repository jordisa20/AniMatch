//
//  HomeView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct HomeView: View {
    @State private var selectedAnime: Anime? = nil
    
    let mockHomeAnime: [Anime] = [
        Anime(title: "Attack on Titan", image: "aot", genres: ["Action", "Thriller"],
              synopsis: "Humanity fights to survive against Titans outside the walls."),
        Anime(title: "Jujutsu Kaisen", image: "jjk", genres: ["Action", "Supernatural"],
              synopsis: "Yuji Itadori enters the world of curses and sorcery."),
        Anime(title: "Demon Slayer", image: "ds", genres: ["Action"],
              synopsis: "Tanjiro becomes a demon slayer to cure his sister.")
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.aniBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 24) {   // ← L spacing

                        // Start Quiz Button
                        NavigationLink {
                            QuizView()
                        } label: {
                            Text("Start New Quiz")
                                .font(.system(size: 20, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.aniAccent)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }
                        .padding(.top, 24)   // ← L top spacing

                        // Recommended Section
                        Text("Recommended For You")
                            .font(.title2.bold())
                            .foregroundColor(Color.aniPrimaryText)
                            .padding(.horizontal, 8)
                            .padding(.bottom, 8)   // ← S spacing

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 14) {   // ← standard card spacing
                                ForEach(mockHomeAnime) { anime in
                                    Image(anime.image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 110, height: 170)
                                        .cornerRadius(10)
                                        .shadow(color: Color.aniAccent.opacity(0.25), radius: 6)
                                        .onTapGesture {
                                            selectedAnime = anime
                                        }
                                }
                            }
                            .padding(.horizontal, 8) // ← S horizontal
                        }

                        // Continue Watching Section
                        Text("Continue Watching")
                            .font(.title2.bold())
                            .foregroundColor(Color.aniPrimaryText)
                            .padding(.horizontal, 8)
                            .padding(.bottom, 8)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 14) {
                                ForEach(mockHomeAnime) { anime in
                                    Image(anime.image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 110, height: 170)
                                        .cornerRadius(10)
                                        .shadow(color: Color.aniAccent.opacity(0.25), radius: 6)
                                        .onTapGesture {
                                            selectedAnime = anime
                                        }
                                }
                            }
                            .padding(.horizontal, 8)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 40)   // ← XXL bottom padding
                }
            }
        }
        .navigationDestination(item: $selectedAnime) { anime in
            AnimeDetailView(
                anime: anime,
                origin: .home,
                currentStep: .constant(0)
            )
        }
    }
}

#Preview {
    HomeView()
}


