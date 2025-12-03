//
//  QuizTile.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/3/25.
//

import SwiftUI

struct QuizTile: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Text(title)
            .font(.system(size: 16, weight: .medium))
            .foregroundColor(isSelected ? .white : Color.aniPrimaryText)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.aniAccent : Color.aniCardBackground)
            )
            .onTapGesture {
                action()
            }
    }
}
