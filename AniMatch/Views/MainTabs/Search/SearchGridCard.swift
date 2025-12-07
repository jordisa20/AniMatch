//
//  SearchGridCard.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/4/25.
//

import SwiftUI

struct SearchGridCard: View {
    let anime: Anime
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            VStack(alignment: .leading, spacing: 8) {

                // POSTER IMAGE
                CachedAsyncImage(url: URL(string: anime.imageUrl)) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    ProgressView()
                }
                .frame(width: UIScreen.main.bounds.width * 0.42,
                       height: UIScreen.main.bounds.width * 0.60)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .shadow(radius: 3)

                // TITLE
                Text(anime.title)
                    .font(.callout.weight(.semibold))
                    .foregroundColor(Color.aniPrimaryText)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
        }
        .buttonStyle(.plain)
    }
}
