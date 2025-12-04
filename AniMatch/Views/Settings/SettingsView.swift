//
//  SettingsView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/2/25.
//

import SwiftUI
import FirebaseAuth

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var isLoggedIn: Bool
    @State private var showLogoutConfirm = false

    @AppStorage("isDarkMode") private var isDarkMode = false
    @AppStorage("accentColorHex") private var accentColorHex: String = "#A273FF"
    @AppStorage("username") private var username: String = "Guest"

    var body: some View {
        ZStack {
            Color.aniBackground.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {

                    // APPEARANCE CARD
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Appearance")
                            .font(.title3.bold())
                            .foregroundColor(Color.aniPrimaryText)

                        Toggle("Dark Mode", isOn: $isDarkMode)
                            .toggleStyle(SwitchToggleStyle(tint: Color.aniAccent))
                            .foregroundColor(Color.aniPrimaryText)

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Accent Color")
                                .foregroundColor(Color.aniPrimaryText)

                            ColorPicker(
                                "Select Accent Color",
                                selection: Binding(
                                    get: { Color(hexValue: accentColorHex) },
                                    set: { newValue in
                                        accentColorHex = newValue.toHex()
                                    }
                                )
                            )
                            .labelsHidden()

                            // Small live preview row
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(Color(hexValue: accentColorHex))
                                    .frame(width: 18, height: 18)

                                Text("Preview")
                                    .font(.caption)
                                    .foregroundColor(Color.aniSecondaryText)
                            }
                        }
                    }
                    .padding(16)
                    .background(Color.aniCardBackground)
                    .cornerRadius(16)
                    .padding(.horizontal, 20)

                    // ACCOUNT CARD
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Account")
                            .font(.title3.bold())
                            .foregroundColor(Color.aniPrimaryText)

                        HStack {
                            Text("Username")
                                .foregroundColor(Color.aniSecondaryText)
                            Spacer()
                            Text(username.isEmpty ? "Guest" : username)
                                .foregroundColor(Color.aniPrimaryText)
                        }
                        .font(.callout)

                        Text("Avatar can be updated from your Profile page.")
                            .font(.caption)
                            .foregroundColor(Color.aniSecondaryText)
                    }
                    .padding(16)
                    .background(Color.aniCardBackground)
                    .cornerRadius(16)
                    .padding(.horizontal, 20)

                    // LOG OUT BUTTON
                    Button(role: .destructive) {
                        showLogoutConfirm = true
                    } label: {
                        Text("Log Out")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red.opacity(0.9))
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .alert("Log Out?", isPresented: $showLogoutConfirm) {
                        Button("Cancel", role: .cancel) {}

                        Button("Log Out", role: .destructive) {
                            do {
                                try Auth.auth().signOut()
                            } catch {
                                print("Firebase Sign-Out Error:", error.localizedDescription)
                            }
                            isLoggedIn = false   // return to login screen
                        }
                    } message: {
                        Text("Are you sure you want to log out?")
                    }

                    Spacer(minLength: 32)
                }
                .padding(.top, 24)
            }
        }
        .navigationTitle("Settings")
        .foregroundColor(.white)
    }
}
