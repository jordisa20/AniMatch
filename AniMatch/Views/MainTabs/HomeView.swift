//
//  HomeView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct HomeView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color("GradientTop"),
                        Color("GradientBottom")
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 26) {
                        
                        // Start Quiz button
                        NavigationLink {
                            QuizView()
                        } label: {
                            Text("Start New Quiz")
                                .font(.system(size: 20, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.white.opacity(0.9))
                                .foregroundColor(Color("AccentPurple"))
                                .cornerRadius(12)
                        }
                        .padding(.top, 12)
                        
                        // Recommended For You
                        Text("Recommended For You")
                            .font(.title2.bold())
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 14) {
                                ForEach(0..<5, id: \.self) { _ in
                                    Rectangle()
                                        .fill(Color.white.opacity(0.1))
                                        .frame(width: 110, height: 170)
                                        .cornerRadius(10)
                                        .overlay(
                                            Text("Poster")
                                                .foregroundColor(.white.opacity(0.7))
                                        )
                                }
                            }
                            .padding(.horizontal, 8)
                        }
                        
                        // Continue Watching
                        Text("Continue Watching")
                            .font(.title2.bold())
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 14) {
                                ForEach(0..<3, id: \.self) { _ in
                                    Rectangle()
                                        .fill(Color.white.opacity(0.1))
                                        .frame(width: 110, height: 170)
                                        .cornerRadius(10)
                                        .overlay(
                                            Text("Poster")
                                                .foregroundColor(.white.opacity(0.7))
                                        )
                                }
                            }
                            .padding(.horizontal, 8)
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
        }
    }
}

#Preview {
    HomeView()
}


