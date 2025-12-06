//
//  TasteQuizView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/5/25.
//

import SwiftUI

/// Entry screen for the quiz.
/// Home → QuizCTA (NavigationLink) → TasteQuizView
/// From here the user chooses experienced vs new-to-anime.
struct TasteQuizView: View {
    var body: some View {
        ZStack {
            Color.aniBackground.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 24) {
                // HEADER
                VStack(alignment: .leading, spacing: 8) {
                    Text("Let’s Find Your Next Anime")
                        .font(.title.bold())
                        .foregroundColor(.aniPrimaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)

                    Text("We’ll ask a couple quick questions and then recommend anime that match your taste.")
                        .font(.subheadline)
                        .foregroundColor(Color.aniSecondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 24)

                // QUESTION
                VStack(alignment: .leading, spacing: 12) {
                    Text("Have you watched anime before?")
                        .font(.headline)
                        .foregroundColor(Color.aniPrimaryText)

                    // EXPERIENCED
                    NavigationLink {
                        TasteAnimePickerView()
                    } label: {
                        QuizChoiceCard(
                            title: "Yes, I’ve watched anime",
                            subtitle: "Recommend based on shows I already like.",
                            icon: "play.circle.fill",
                            accent: Color.aniAccent
                        )
                    }

                    // NEW TO ANIME
                    NavigationLink {
                        TasteNewToAnimeView()
                    } label: {
                        QuizChoiceCard(
                            title: "No, I’m new to anime",
                            subtitle: "Match me based on the shows and stories I already like.",
                            icon: "sparkles",
                            accent: Color.aniAccent
                        )
                    }
                }

                Spacer()
            }
            .padding(.horizontal, 20)
        }
        // ✅ Back arrow to Home from here
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Reusable large choice card
private struct QuizChoiceCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let accent: Color

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(accent.opacity(0.18))
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(accent)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Color.aniPrimaryText)

                Text(subtitle)
                    .font(.system(size: 13))
                    .foregroundColor(Color.aniSecondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(Color.aniSecondaryText)
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 16)
        .background(Color.aniCardBackground)
        .cornerRadius(18)
        .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 4)
    }
}
