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

    @StateObject var watchlistModel = WatchlistModel()

    @AppStorage("isDarkMode") private var isDarkMode = false
    @AppStorage("accentColor") private var accentColorName: String = "AccentPurple"
    @AppStorage("accentColorHex") private var accentColorHex: String = "#A273FF"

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
                        .tintedAccentColor(Color(hex: accentColorHex))   // <- ADD THIS
                }
            }
            .preferredColorScheme(isDarkMode ? .dark : .light)
            .tint(Color(accentColorName))   // ← accent color now works globally
        }
    }
}


