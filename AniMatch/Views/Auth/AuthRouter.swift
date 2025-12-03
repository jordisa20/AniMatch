//
//  AuthRouter.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct AuthRouter: View {
    @Binding var isLoggedIn: Bool
    @State private var showSignUp = false

    var body: some View {
        NavigationStack {
            if isLoggedIn {
                MainTabView(isLoggedIn: $isLoggedIn)
            } else if showSignUp {
                SignUpView(isLoggedIn: $isLoggedIn)
            } else {
                LoginView(isLoggedIn: $isLoggedIn, showSignUp: $showSignUp)
                    .navigationDestination(isPresented: $showSignUp) {
                        SignUpView(isLoggedIn: $isLoggedIn)
                    }
            }
        }
    }
}

