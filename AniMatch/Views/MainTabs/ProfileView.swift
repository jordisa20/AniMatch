//
//  ProfileView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct ProfileView: View {
    @Binding var isLoggedIn: Bool
    
    @EnvironmentObject var watchlistModel: WatchlistModel
    @AppStorage("username") private var username: String = "Guest"
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [Color("GradientTop"), Color("GradientBottom")],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 28) {
                        
                        // Avatar circle + username
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(Color.white.opacity(0.15))
                                    .frame(width: 90, height: 90)
                                
                                Text(initials(from: username))
                                    .font(.system(size: 32, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            
                            Text(username.isEmpty ? "Guest" : username)
                                .font(.title2.bold())
                                .foregroundColor(.white)
                        }
                        .padding(.top, 24)
                        
                        // Stats area
                        HStack(spacing: 18) {
                            statCard(
                                label: "Watching",
                                value: watchlistModel.watchlist.count
                            )
                            
                            statCard(
                                label: "Completed",
                                value: watchlistModel.completed.count
                            )
                            
                            statCard(
                                label: "Total",
                                value: watchlistModel.watchlist.count
                                     + watchlistModel.completed.count
                            )
                        }
                        .padding(.horizontal, 16)
                        
                        // Buttons
                        VStack(spacing: 16) {
                            // Restart Quiz
                            NavigationLink {
                                QuizView()
                            } label: {
                                Text("Restart Quiz")
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.white.opacity(0.9))
                                    .foregroundColor(Color("AccentPurple"))
                                    .font(.system(size: 18, weight: .semibold))
                                    .cornerRadius(12)
                            }
                            
                            // Settings
                            NavigationLink {
                                SettingsView(isLoggedIn: .constant(false))   // temporary placeholder
                            } label: {
                                Text("Settings")
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.white.opacity(0.16))
                                    .foregroundColor(.white)
                                    .font(.system(size: 16, weight: .medium))
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.white.opacity(0.4), lineWidth: 1)
                                    )
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 10)
                        
                        Spacer(minLength: 40)
                    }
                }
            }
            .navigationTitle("Profile")
            .foregroundColor(.white)
        }
    }
    
    // MARK: - Small helpers
    
    private func initials(from name: String) -> String {
        let parts = name.split(separator: " ")
        if parts.count >= 2 {
            return "\(parts[0].first ?? "J")\(parts[1].first ?? "J")"
        } else if let first = name.first {
            return String(first).uppercased()
        } else {
            return "A"
        }
    }
    
    private func statCard(label: String, value: Int) -> some View {
        VStack(spacing: 6) {
            Text("\(value)")
                .font(.title2.bold())
                .foregroundColor(.white)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.white.opacity(0.8))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.white.opacity(0.12))
        .cornerRadius(14)
    }
}
