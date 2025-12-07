//
//  SignUpView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct SignUpView: View {
    @Environment(\.dismiss) private var dismiss

    @Binding var isLoggedIn: Bool
    
    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var signupError = ""
    
    let db = Firestore.firestore()
    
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
                    if username.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty {
                        signupError = "All fields are required."
                    } else if password != confirmPassword {
                        signupError = "Passwords do not match."
                    } else {
                        signupError = ""

                        // 1️⃣ Create Firebase Auth user
                        Auth.auth().createUser(withEmail: email, password: password) { result, error in
                            if let error = error {
                                signupError = error.localizedDescription
                                return
                            }

                            guard let user = result?.user else {
                                signupError = "Unexpected error creating account."
                                return
                            }

                            // 2️⃣ Save username in Firestore under users/{uid}
                            let userData: [String: Any] = [
                                "username": username,
                                "email": email,
                                "createdAt": FieldValue.serverTimestamp()
                            ]

                            db.collection("users").document(user.uid).setData(userData) { error in
                                if let error = error {
                                    signupError = "Failed writing user profile: \(error.localizedDescription)"
                                    return
                                }

                                // 3️⃣ Clear previous user's avatar when new user signs up
                                UserDefaults.standard.removeObject(forKey: "avatarImageData")
                                
                                // 4️⃣ Store username locally for use in ProfileView, etc
                                storedUsername = username

                                // 5️⃣ Clear the explicit logout flag on successful signup
                                UserDefaults.standard.set(false, forKey: "hasExplicitlyLoggedOut")

                                // 6️⃣ Mark user as logged in
                                isLoggedIn = true
                                dismiss()
                            }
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

