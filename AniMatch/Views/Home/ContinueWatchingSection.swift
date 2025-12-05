//
//  ContinueWatchingSection.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/4/25.
//

import SwiftUI

struct ContinueWatchingSection: View {
    let animes: [Anime]
    var onSelect: (Anime) -> Void   // 👈 Pass selection back to HomeView

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Continue Watching")
                .font(.title3.weight(.semibold))
                .foregroundColor(Color.aniPrimaryText)
                .padding(.horizontal, 4)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 18) {
                    ForEach(animes) { anime in
                        ContinueWatchingCard(anime: anime)
                            .onTapGesture {
                                onSelect(anime)   // 👈 Navigates properly
                            }
                    }
                }
                .padding(.horizontal, 4)
                .padding(.vertical, 8)
            }
        }
    }
}


