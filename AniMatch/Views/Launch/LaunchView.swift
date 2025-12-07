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
            // FIXED GRADIENT FOR BRANDING (unchanged by accent settings)
            LinearGradient(
                colors: [
                    Color("GradientTop"),      // your original purple
                    Color("GradientBottom")   // your original deep purple/black
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 32) {

                // MUCH BIGGER LOGO
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 240)                      // was 180 → now 240 for impact
                    .shadow(
                        color: Color("AccentPurple").opacity(0.5),
                        radius: 14,
                        x: 0,
                        y: 8
                    )
                    .scaleEffect(1.05)
                    .animation(.spring(response: 0.6, dampingFraction: 0.7), value: 1.0)


                // TAGLINE
                Text("\"Let your taste build the perfect watchlist.\"")
                    .font(.title3.weight(.semibold))        // slightly larger and bolder
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white.opacity(0.92))
                    .padding(.horizontal, 40)
                
                // STUDENT INFO
                Text("Jordan Johnson - Z23619354")
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.white.opacity(0.75))
                    .padding(.top, 8)
            }
        }
    }
}

#Preview {
    LaunchView()
}
