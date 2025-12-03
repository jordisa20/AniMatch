//
//  AniBackground.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/3/25.
//

import SwiftUI

struct AniBackground: View {
    var body: some View {
        LinearGradient(
            colors: [
                Color.aniAccent.opacity(0.9),
                Color.aniBackground
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}
