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
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color("GradientTop"),
                        Color("GradientBottom")
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 26) {
                        
                        // Start Quiz
                        NavigationLink {
                            QuizView()
                        } label: {
                            Text("Start New Quiz")
                                .font(.system(size: 20, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.white.opacity(0.9))
                                .foregroundColor(Color("AccentPurple"))
                                .cornerRadius(12)
                        }
                        .padding(.top, 12)
                        
                        // Recommended For You
                        Text("Recommended For You")
                            .font(.title2.bold())
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 14) {
                                ForEach(mockHomeAnime) { anime in
                                    Image(anime.image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 110, height: 170)
                                        .cornerRadius(10)
                                        .onTapGesture {
                                            selectedAnime = anime
                                        }
                                }
                            }
                            .padding(.horizontal, 8)
                        }
                        
                        // Continue Watching (using mock for now)
                        Text("Continue Watching")
                            .font(.title2.bold())
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 14) {
                                ForEach(mockHomeAnime) { anime in
                                    Image(anime.image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 110, height: 170)
                                        .cornerRadius(10)
                                        .onTapGesture {
                                            selectedAnime = anime
                                        }
                                }
                            }
                            .padding(.horizontal, 8)
                        }
                    }
                    .padding(.horizontal, 16)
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


