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
        if isLoggedIn {
            // Only the MAIN APP gets NavigationStack
            MainTabView(isLoggedIn: $isLoggedIn)
        } else {
            // Login & Sign Up should NOT be inside a NavigationStack
            LoginView(isLoggedIn: $isLoggedIn, showSignUp: $showSignUp)
                .fullScreenCover(isPresented: $showSignUp) {
                    SignUpView(isLoggedIn: $isLoggedIn)
                }
        }
    }
}


