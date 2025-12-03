//
//  SignUpView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI

struct SignUpView: View {
    @Environment(\.dismiss) private var dismiss

    @Binding var isLoggedIn: Bool
    
    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var signupError = ""
    
    @AppStorage("username") private var storedUsername: String = "Guest"
    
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
            
            VStack(spacing: 18) {
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 140)
                    .padding(.bottom, 6)
                
                Text("AniMatch")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.bottom, 8)
                
                // INPUTS
                Group {
                    TextField("Username", text: $username)
                    TextField("Email", text: $email)
                    SecureField("Password", text: $password)
                    SecureField("Confirm Password", text: $confirmPassword)
                }
                .padding()
                .background(Color.white.opacity(0.12))
                .cornerRadius(10)
                .foregroundColor(.white)
                .textInputAutocapitalization(.never)
                
                // CREATE ACCOUNT BUTTON
                Button(action: {
                    if username.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty {
                        signupError = "All fields are required."
                    } else if password != confirmPassword {
                        signupError = "Passwords do not match."
                    } else {
                        signupError = ""
                        
                        // Save username for Profile screen
                        storedUsername = username
                        
                        isLoggedIn = true
                        dismiss()
                    }

                }) {
                    Text("Create Account")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white.opacity(0.9))
                        .foregroundColor(Color("AccentPurple"))
                        .font(.system(size: 18, weight: .semibold))
                        .cornerRadius(10)
                }
                .padding(.top, 6)
                
                if !signupError.isEmpty {
                    Text(signupError)
                        .foregroundColor(.red)
                        .font(.subheadline)
                        .padding(.top, 4)
                }
                
                // LOGIN LINK
                HStack {
                    Text("Already have an account?")
                        .foregroundColor(.white.opacity(0.8))
                        .font(.subheadline)
                    
                    Button("Login") {
                        dismiss()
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
    SignUpView(isLoggedIn: .constant(false))
}

