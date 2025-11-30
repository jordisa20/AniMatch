//
//  HomeView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct HomeView: View {
    
    // Temporary mock data for now – later we load real results
    let recommendedAnime = [
        Anime(title: "Naruto", image: "naruto"),
        Anime(title: "Attack on Titan", image: "aot"),
        Anime(title: "Jujutsu Kaisen", image: "jjk")
    ]
    let continueWatching = [
        Anime(title: "Attack on Titan", image: "aot"),
        Anime(title: "Jujutsu Kaisen", image: "jjk")
    ]
    
    var body: some View {
        NavigationStack {
            ZStack{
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
                        
                        // Start Quiz button
                        NavigationLink(destination: QuizGenresView()) {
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
                                ForEach(recommendedAnime) { anime in
                                    NavigationLink(destination: AnimeDetailView()) {
                                        VStack(alignment: .leading, spacing: 6) {
                                            Image(anime.image)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 110, height: 170)
                                                .clipped()
                                                .cornerRadius(10)

                                            Text(anime.title)
                                                .font(.caption)
                                                .foregroundColor(.white)
                                                .lineLimit(1)
                                                .frame(width: 110, alignment: .leading)
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 8)
                        }
                        
                        // Continue Watching
                        Text("Continue Watching")
                            .font(.title2.bold())
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 14) {
                                ForEach(continueWatching) { anime in
                                    NavigationLink(destination: AnimeDetailView()) {
                                        VStack(alignment: .leading, spacing: 6) {
                                            Image(anime.image)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 110, height: 170)
                                                .clipped()
                                                .cornerRadius(10)

                                            Text(anime.title)
                                                .font(.caption)
                                                .foregroundColor(.white)
                                                .lineLimit(1)
                                                .frame(width: 110, alignment: .leading)
                                        }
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
    }
}

#Preview {
    HomeView()
}

