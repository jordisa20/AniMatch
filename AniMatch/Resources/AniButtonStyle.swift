//
//  AniButtonStyle.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/3/25.
//

import SwiftUI

struct AniButtonStyle: ButtonStyle {
    var filled: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AniFont.button)
            .foregroundColor(filled ? .white : Color.aniAccent)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                filled ?
                    Color.aniAccent :
                    Color.clear
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.aniAccent, lineWidth: filled ? 0 : 2)
            )
            .cornerRadius(12)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
