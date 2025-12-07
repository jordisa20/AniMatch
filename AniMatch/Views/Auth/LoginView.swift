//
//  LoginView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct LoginView: View {
    @Binding var isLoggedIn: Bool
    @Binding var showSignUp: Bool
    
    @State private var email = ""
    @State private var password = ""
    @State private var loginError = ""
    
    @AppStorage("username") private var storedUsername: String = "Guest"
    
    let db = Firestore.firestore()
    
    var body: some View {
        ZStack {
            // FIXED GRADIENT — does NOT change with accent or theme
            LinearGradient(
                colors: [
                    Color("GradientTop"),
                    Color("GradientBottom")
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 22) {
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 220)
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

                // LOGIN BUTTON
                Button(action: {
                    if email.isEmpty || password.isEmpty {
                        loginError = "Please enter email and password."
                    } else {
                        loginError = ""

                        Auth.auth().signIn(withEmail: email, password: password) { result, error in
                            if let error = error {
                                loginError = error.localizedDescription
                                return
                            }

                            guard let user = result?.user else {
                                loginError = "Unexpected error logging in."
                                return
                            }

                            // Fetch Firestore username
                            db.collection("users").document(user.uid).getDocument { snapshot, error in

                                if let error = error {
                                    loginError = "Failed loading user profile: \(error.localizedDescription)"
                                    return
                                }

                                // Clear previous user's avatar when new user logs in
                                UserDefaults.standard.removeObject(forKey: "avatarImageData")
                                
                                if let data = snapshot?.data(),
                                   let savedUsername = data["username"] as? String {

                                    storedUsername = savedUsername

                                } else {
                                    storedUsername = email.components(separatedBy: "@").first ?? "User"
                                }

                                // Clear the explicit logout flag on successful login
                                UserDefaults.standard.set(false, forKey: "hasExplicitlyLoggedOut")
                                
                                isLoggedIn = true
                            }
                        }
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
