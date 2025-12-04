//
//  MainTabView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct MainTabView: View {
    @Binding var isLoggedIn: Bool

    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }

            NavigationStack {
                QuizView()
            }
            .tabItem {
                Image(systemName: "questionmark.circle.fill")
                Text("Quiz")
            }

            WatchlistView()
                .tabItem {
                    Image(systemName: "bookmark.fill")
                    Text("Watchlist")
                }

            ProfileView(isLoggedIn: $isLoggedIn)
                .tabItem {
                    Image(systemName: "person.fill")
                    Text("Profile")
                }
        }
        // Let the app-wide tint (from AniMatchApp) control accent color
        .toolbar(.visible, for: .tabBar)
    }
}


#Preview {
    MainTabView(isLoggedIn: .constant(true))
}

