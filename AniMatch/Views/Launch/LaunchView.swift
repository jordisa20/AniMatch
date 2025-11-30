//
//  LaunchView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct LaunchView: View {
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color("GradientTop"),
                    Color("GradientBottom")
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 28) {
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 180)
                    .shadow(color: Color("AccentPurple").opacity(0.5), radius: 12, x: 0, y: 6)

                Text("“Let your taste build the perfect watchlist.”")
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white.opacity(0.9))
                    .padding(.horizontal, 32)
            }
        }
    }
}

#Preview {
    LaunchView()
}
