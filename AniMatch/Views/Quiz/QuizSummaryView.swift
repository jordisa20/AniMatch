//
//  QuizSummaryView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct QuizSummaryView: View {
    @Binding var quizModel: QuizModel
    @Binding var currentStep: Int
    
    var onGenerateRecommendations: (() -> Void)?
    
    var body: some View {
        ZStack {
            Color.aniBackground.ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    
                    Text("Review Your Picks")
                        .font(.title.bold())
                        .foregroundColor(Color.aniPrimaryText)
                    
                    summarySection("Genres", quizModel.selectedGenres)
                    summarySection("Themes", quizModel.selectedThemes)
                    summarySection("Characters", quizModel.selectedCharacters)
                    
                    Button {
                        onGenerateRecommendations?()
                    } label: {
                        Text("Generate Recommendations")
                            .font(.system(size: 18, weight: .semibold))
                            .frame(maxWidth: .infinity, minHeight: 50)
                            .foregroundColor(.white)
                            .background(Color.aniAccent)
                            .cornerRadius(12)
                    }
                    .padding(.top, 10)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
            }
        }
    }
    
    @ViewBuilder
    func summarySection(_ title: String, _ items: [String]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.title3.weight(.semibold))
                .foregroundColor(Color.aniPrimaryText)
            
            if items.isEmpty {
                Text("None selected")
                    .foregroundColor(Color.aniSecondaryText)
            } else {
                ForEach(items, id: \.self) { item in
                    Text("• \(item)")
                        .foregroundColor(Color.aniPrimaryText)
                }
            }
        }
        .padding()
        .background(Color.aniCardBackground)
        .cornerRadius(12)
    }
}
