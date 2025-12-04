//
//  HomeView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct HomeView: View {
    @State private var selectedAnime: Anime? = nil
    @AppStorage("accentColorHex") private var accentColorHex: String = "#6C4DFF"
    
    // TEMP MOCK DATA — replace with API later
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
                // Light mode: White
                // Dark mode: Black
                Color.aniBackground
                    .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 28) {
                        
                        // -------------------------------------
                        // MARK: Start Quiz Button
                        // -------------------------------------
                        NavigationLink {
                            QuizView()
                        } label: {
                            Text("Start Anime Quiz")
                                .font(.system(size: 18, weight: .semibold))
                                .frame(maxWidth: .infinity, minHeight: 50)
                                .foregroundColor(.white)
                                .background(Color.aniAccent)
                                .cornerRadius(12)
                        }
                        .padding(.top, 8)
                        
                        // -------------------------------------
                        // MARK: Recommended Section
                        // -------------------------------------
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Recommended For You")
                                .font(.title3.weight(.semibold))
                                .foregroundColor(Color.aniPrimaryText)
                                .padding(.horizontal, 4)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 16) {
                                    ForEach(mockHomeAnime) { anime in
                                        AnimeCard(anime: anime) {
                                            selectedAnime = anime
                                        }
                                    }
                                }
                                .padding(.horizontal, 4)
                            }
                        }
                        
                        // -------------------------------------
                        // MARK: Continue Watching Section
                        // -------------------------------------
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Continue Watching")
                                .font(.title3.weight(.semibold))
                                .foregroundColor(Color.aniPrimaryText)
                                .padding(.horizontal, 4)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 16) {
                                    ForEach(mockHomeAnime) { anime in
                                        AnimeCard(anime: anime) {
                                            selectedAnime = anime
                                        }
                                    }
                                }
                                .padding(.horizontal, 4)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                }
            }
            .navigationTitle("AniMatch")
            .navigationBarTitleDisplayMode(.large)
            .navigationDestination(item: $selectedAnime) { anime in
                AnimeDetailView(
                    anime: anime,
                    origin: .home,
                    currentStep: .constant(0)
                )
            }
        }
        .task {
            do {
                let result: JikanAnimeResponse = try await JikanService.shared.fetch(.topAnime)

                let converted = result.data.map { Anime.fromJikan($0) }

                print("Converted Anime Models:")
                for anime in converted.prefix(5) {
                    print("\(anime.title) – \(anime.imageUrl)")
                }
            } catch {
                print("Error:", error)
            }
        }
    }
}
    


#Preview {
    HomeView()
}
