//
//  AniMatchApp.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

@main
struct AniMatchApp: App {
    @State private var isLoggedIn = false
    @State private var showSignUp = false
    
    var body: some Scene {
        WindowGroup {
            if isLoggedIn {
                MainTabView()
            } else {
                NavigationStack {
                    LoginView(
                        isLoggedIn: $isLoggedIn,
                        showSignUp: $showSignUp
                    )
                }
            }
        }
    }
}

