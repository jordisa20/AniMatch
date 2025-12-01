//
//  MainTabView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            
            HomeView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
            
            QuizView()
                .tabItem {
                    Image(systemName: "questionmark.circle.fill")
                    Text("Quiz")
                }
                .id(UUID())
            
            WatchlistView()
                .tabItem {
                    Image(systemName: "bookmark.fill")
                    Text("Watchlist")
                }
            
            ProfileView()
                .tabItem {
                    Image(systemName: "person.fill")
                    Text("Profile")
                }
        }
        .accentColor(Color("AccentPurple")) // matches Figma
        .toolbar(.visible, for: .tabBar)
    }
}

#Preview {
    MainTabView()
}
