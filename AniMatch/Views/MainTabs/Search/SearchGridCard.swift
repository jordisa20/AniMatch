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
                AsyncImage(url: URL(string: anime.imageUrl)) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    case .empty:
                        ProgressView()
                    default:
                        Rectangle().fill(Color.gray.opacity(0.3))
                    }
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
