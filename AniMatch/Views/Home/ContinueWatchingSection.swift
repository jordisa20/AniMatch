//
//  ContinueWatchingSection.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/4/25.
//

import SwiftUI

struct ContinueWatchingSection: View {
    let animes: [Anime]
    @State private var selectedAnime: Anime? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Continue Watching")
                .font(.title3.weight(.semibold))
                .foregroundColor(Color.aniPrimaryText)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(animes) { anime in
                        ContinueWatchingCard(anime: anime) {
                            selectedAnime = anime
                        }
                    }
                }
                .padding(.horizontal, 4)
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

