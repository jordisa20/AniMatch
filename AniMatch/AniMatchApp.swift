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
    @AppStorage("hasExplicitlyLoggedOut") private var hasExplicitlyLoggedOut = false
    
    init() {
        FirebaseApp.configure()
        
        // Check if user explicitly logged out - if so, don't auto-login
        let hasExplicitlyLoggedOut = UserDefaults.standard.bool(forKey: "hasExplicitlyLoggedOut")
        
        if hasExplicitlyLoggedOut {
            // User explicitly logged out, sign them out from Firebase and don't auto-login
            try? Auth.auth().signOut()
            // Keep isLoggedIn as false
        } else if Auth.auth().currentUser != nil {
            // User is authenticated and hasn't explicitly logged out - auto-login
            _isLoggedIn = State(initialValue: true)
        }
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                if showLaunch {
                    LaunchView()
                        .environmentObject(watchlistModel)
                        .transition(.opacity)
                        .zIndex(1)
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                withAnimation(.easeInOut(duration: 0.5)) {
                                    showLaunch = false
                                }
                            }
                        }
                } else {
                    AuthRouter(isLoggedIn: $isLoggedIn)
                        .environmentObject(watchlistModel)
                        .preferredColorScheme(isDarkMode ? .dark : .light)
                        .tint(Color(hexValue: accentColorHex))  // use ONLY the hex-based accent
                        .transition(.opacity)
                        .zIndex(0)
                }
            }
            .preferredColorScheme(isDarkMode ? .dark : .light)
            .animation(.easeInOut(duration: 0.5), value: showLaunch)
        }
    }
}



