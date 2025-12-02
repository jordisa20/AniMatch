//
//  AniMatchApp.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

@main
struct AniMatchApp: App {
    @State private var showLaunch = true
    @State private var isLoggedIn = false
    @StateObject var watchlistModel = WatchlistModel()    // persistent Watchlist storage

    var body: some Scene {
        WindowGroup {
            if showLaunch {
                LaunchView()
                    .environmentObject(watchlistModel)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            withAnimation {
                                showLaunch = false
                            }
                        }
                    }
            } else {
                AuthRouter(isLoggedIn: $isLoggedIn)
                    .environmentObject(watchlistModel)   // NOW it travels to whole app
            }
        }
    }
}

