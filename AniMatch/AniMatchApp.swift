//
//  AniMatchApp.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI
import FirebaseCore
import FirebaseAuth   // we’ll use this in init too

@main
struct AniMatchApp: App {
    @State private var showLaunch = true
    @State private var isLoggedIn = false

    @StateObject var watchlistModel = WatchlistModel()

    @AppStorage("isDarkMode") private var isDarkMode = false
    @AppStorage("accentColorHex") private var accentColorHex: String = "#A273FF"
    
    init() {
        FirebaseApp.configure()
        // If a user is already logged in from a previous session, keep them logged in
        if Auth.auth().currentUser != nil {
            _isLoggedIn = State(initialValue: true)
        }
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if showLaunch {
                    LaunchView()
                        .environmentObject(watchlistModel)
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                showLaunch = false
                            }
                        }
                } else {
                    AuthRouter(isLoggedIn: $isLoggedIn)
                        .environmentObject(watchlistModel)
                        .preferredColorScheme(isDarkMode ? .dark : .light)
                        .tint(Color(hexValue: accentColorHex))  // use ONLY the hex-based accent
                }
            }
            .preferredColorScheme(isDarkMode ? .dark : .light)
        }
    }
}



