//
//  SignUpView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI
import FirebaseAuth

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
            // FIXED GRADIENT — does NOT change with accent or dark mode
            LinearGradient(
                colors: [
                    Color("GradientTop"),
                    Color("GradientBottom")
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 18) {

                // Logo
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 220)
                    .padding(.bottom, 6)

                // Title
                Text("AniMatch")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.bottom, 8)

                // INPUT FIELDS
                Group {
                    TextField("Username", text: $username)
                        .padding()
                        .background(Color.white.opacity(0.12))
                        .cornerRadius(10)
                        .foregroundColor(.white)
                        .textInputAutocapitalization(.never)

                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .padding()
                        .background(Color.white.opacity(0.12))
                        .cornerRadius(10)
                        .foregroundColor(.white)
                        .textInputAutocapitalization(.never)

                    SecureField("Password", text: $password)
                        .padding()
                        .background(Color.white.opacity(0.12))
                        .cornerRadius(10)
                        .foregroundColor(.white)

                    SecureField("Confirm Password", text: $confirmPassword)
                        .padding()
                        .background(Color.white.opacity(0.12))
                        .cornerRadius(10)
                        .foregroundColor(.white)
                }

                // ERROR MESSAGE
                if !signupError.isEmpty {
                    Text(signupError)
                        .foregroundColor(.red)
                        .font(.subheadline)
                }

                // CREATE ACCOUNT BUTTON
                Button(action: {
                    // basic validation
                    if username.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty {
                        signupError = "All fields are required."
                    } else if password != confirmPassword {
                        signupError = "Passwords do not match."
                    } else {
                        signupError = ""
                        
                        Auth.auth().createUser(withEmail: email, password: password) { result, error in
                            if let error = error {
                                signupError = error.localizedDescription
                                return
                            }
                            
                            // Optionally update Firebase displayName later via user profile
                            // For now, store username locally like before:
                            storedUsername = username
                            
                            // Mark as logged in
                            isLoggedIn = true
                            dismiss()
                        }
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

