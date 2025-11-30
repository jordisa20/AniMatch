//
//  LoginView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct LoginView: View {
    @Binding var isLoggedIn: Bool
    @Binding var showSignUp: Bool
    
    @State private var email = ""
    @State private var password = ""
    @State private var loginError = ""
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color("GradientTop"),
                    Color("GradientBottom")
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 22) {
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 150)
                    .padding(.bottom, 18)
                
                Text("AniMatch")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                
                // Email field
                TextField("Email", text: $email)
                    .padding()
                    .background(Color.white.opacity(0.12))
                    .cornerRadius(10)
                    .foregroundColor(.white)
                    .textInputAutocapitalization(.never)
                
                // Password field
                SecureField("Password", text: $password)
                    .padding()
                    .background(Color.white.opacity(0.12))
                    .cornerRadius(10)
                    .foregroundColor(.white)
                
                if !loginError.isEmpty {
                    Text(loginError)
                        .foregroundColor(.red)
                        .font(.subheadline)
                }
                
                // Login button
                Button(action: {
                    if email.isEmpty || password.isEmpty {
                        loginError = "Please enter email and password."
                    } else {
                        loginError = ""
                        isLoggedIn = true
                    }
                }) {
                    Text("Login")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white.opacity(0.9))
                        .foregroundColor(Color("AccentPurple"))
                        .font(.system(size: 18, weight: .semibold))
                        .cornerRadius(10)
                }
                .padding(.top, 6)
                
                // Sign up link
                HStack {
                    Text("Don't have an account?")
                        .foregroundColor(.white.opacity(0.8))
                        .font(.subheadline)
                    
                    Button("Sign Up") {
                        showSignUp = true
                    }
                    .foregroundColor(.white)
                    .font(.subheadline.bold())
                }
                .padding(.top, 2)
            }
            .padding(.horizontal, 32)
        }
    }
}

#Preview {
    LoginView(
        isLoggedIn: .constant(false),
        showSignUp: .constant(false)
    )
}
