//
//  ContinueWatchingSection.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/4/25.
//

import SwiftUI

struct ContinueWatchingSection: View {
    let animes: [Anime]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            Text("Continue Watching")
                .font(.title2.bold())
                .foregroundColor(Color.aniPrimaryText)
                .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(animes) { anime in
                        ContinueWatchingCard(anime: anime)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
        .padding(.top, 4)
    }
}
