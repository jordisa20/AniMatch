//
//  MainTabView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct MainTabView: View {
    @Binding var isLoggedIn: Bool
    @EnvironmentObject var watchlistModel: WatchlistModel   // ← REQUIRED for loadFromFirestore()

    var body: some View {
        TabView {

            // ---------------------------------------------------------
            // HOME
            // ---------------------------------------------------------
            NavigationStack {
                HomeView()
            }
            .tabItem {
                Image(systemName: "house.fill")
                Text("Home")
            }

            // ---------------------------------------------------------
            // QUIZ
            // ---------------------------------------------------------
            NavigationStack {
                QuizView()
            }
            .tabItem {
                Image(systemName: "questionmark.circle.fill")
                Text("Quiz")
            }

            // ---------------------------------------------------------
            // WATCHLIST
            // ---------------------------------------------------------
            NavigationStack {
                WatchlistView()
            }
            .tabItem {
                Image(systemName: "bookmark.fill")
                Text("Watchlist")
            }

            // ---------------------------------------------------------
            // PROFILE
            // ---------------------------------------------------------
            NavigationStack {
                ProfileView(isLoggedIn: $isLoggedIn)
            }
            .tabItem {
                Image(systemName: "person.fill")
                Text("Profile")
            }
        }
        .toolbar(.visible, for: .tabBar)
        .onAppear {
            // Load user’s watchlist + completed data when main app loads
            watchlistModel.loadFromFirestore()
        }
    }
}

// ---------------------------------------------------------
// MARK: - PREVIEW
// ---------------------------------------------------------
#Preview {
    MainTabView(isLoggedIn: .constant(true))
        .environmentObject(WatchlistModel())
}
