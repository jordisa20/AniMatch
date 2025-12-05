//
//  QuizCTA.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/4/25.
//

import SwiftUI

struct QuizCTA: View {
    var body: some View {
        NavigationLink {
            TropeQuizView()
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.aniAccent.opacity(0.18))
                        .frame(width: 40, height: 40)
                    Image(systemName: "sparkles")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.aniAccent)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Take the Anime Match Quiz")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(Color.aniPrimaryText)

                    Text("Personalized picks for you")
                        .font(.system(size: 13))
                        .foregroundColor(Color.aniSecondaryText)
                }

                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(Color.aniSecondaryText)
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .background(Color.aniCardBackground)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        }
    }
}
