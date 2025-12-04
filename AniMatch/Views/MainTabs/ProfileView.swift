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
    @AppStorage("accentColorHex") private var accentColorHex = "#6C4DFF"
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.aniBackground.ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 32) {
                        
                        // ---------------------------------------------------
                        // LOGO AT TOP
                        // ---------------------------------------------------
                        Image("Logo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 100)
                            .padding(.top, 8)
                        
                        // ---------------------------------------------------
                        // LARGE AVATAR + USERNAME
                        // ---------------------------------------------------
                        VStack(spacing: 12) {
                            Circle()
                                .fill(Color.aniCardBackground)
                                .frame(width: 110, height: 110)
                                .overlay(
                                    Text(initials(from: username))
                                        .font(.system(size: 32, weight: .semibold))
                                        .foregroundColor(Color.aniAccent)
                                )
                            
                            Text(username.isEmpty ? "Guest" : username)
                                .font(.title2.bold())
                                .foregroundColor(Color.aniPrimaryText)
                        }
                        
                        // ---------------------------------------------------
                        // STATS (same layout you had before)
                        // ---------------------------------------------------
                        HStack(spacing: 16) {
                            statCard(label: "Watching", value: watchlistModel.watchlist.count)
                            statCard(label: "Completed", value: watchlistModel.completed.count)
                            statCard(label: "Total", value: watchlistModel.watchlist.count + watchlistModel.completed.count)
                        }
                        .padding(.horizontal, 20)
                        
                        // ---------------------------------------------------
                        // BUTTONS (ONLY SETTINGS + LOGOUT)
                        // ---------------------------------------------------
                        VStack(spacing: 16) {
                            
                            // Settings Button
                            NavigationLink {
                                SettingsView(isLoggedIn: $isLoggedIn)
                            } label: {
                                Text("Settings")
                                    .font(.system(size: 17, weight: .semibold))
                                    .frame(maxWidth: .infinity, minHeight: 50)
                                    .foregroundColor(Color.aniPrimaryText)
                                    .background(Color.aniCardBackground)
                                    .cornerRadius(14)
                            }
                            
                            // Logout Button
                            Button {
                                isLoggedIn = false
                            } label: {
                                Text("Log Out")
                                    .font(.system(size: 17, weight: .semibold))
                                    .frame(maxWidth: .infinity, minHeight: 50)
                                    .foregroundColor(.white)
                                    .background(Color.red.opacity(0.85))
                                    .cornerRadius(14)
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        Spacer(minLength: 40)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .principal) { EmptyView() } } // Removes "Profile" title
        }
    }
    
    // MARK: - Helpers
    private func initials(from name: String) -> String {
        let parts = name.split(separator: " ")
        if parts.count >= 2 {
            return "\(parts[0].first ?? "A")\(parts[1].first ?? "A")"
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
                .foregroundColor(Color.aniPrimaryText)
            
            Text(label)
                .font(AniFont.caption)
                .foregroundColor(Color.aniSecondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.aniCardBackground)
        .cornerRadius(14)
    }
}

#Preview {
    ProfileView(isLoggedIn: .constant(true))
        .environmentObject(WatchlistModel())
}
