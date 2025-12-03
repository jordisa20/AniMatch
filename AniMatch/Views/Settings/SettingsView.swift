//
//  SettingsView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/2/25.
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var isLoggedIn: Bool
    @State private var showLogoutConfirm = false

    // GLOBAL SETTINGS (persist across app)
    @AppStorage("isDarkMode") private var isDarkMode = false
    @AppStorage("accentColorHex") private var accentColorHex: String = "#A273FF"

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color("GradientTop"), Color("GradientBottom")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 28) {

                    // ----------------------------
                    // MARK: - Appearance
                    // ----------------------------
                    VStack(alignment: .leading, spacing: 16) {

                        Text("Appearance")
                            .font(.title2.bold())
                            .foregroundColor(.white)

                        Toggle("Dark Mode", isOn: $isDarkMode)
                            .toggleStyle(SwitchToggleStyle(tint: Color(hex: accentColorHex)))
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.white.opacity(0.15))
                            .cornerRadius(12)

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Accent Color")
                                .foregroundColor(.white.opacity(0.8))

                            ColorPicker("Select Accent Color", selection: Binding(
                                get: { Color(hex: accentColorHex) },
                                set: { newValue in
                                    accentColorHex = newValue.toHex()
                                }
                            ))
                            .labelsHidden()
                        }
                        .padding()
                        .background(Color.white.opacity(0.15))
                        .cornerRadius(12)

                    } // end appearance section


                    // ----------------------------
                    // MARK: - Logout Button
                    // ----------------------------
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
                    .alert("Log Out?", isPresented: $showLogoutConfirm) {
                        Button("Cancel", role: .cancel) {}

                        Button("Log Out", role: .destructive) {
                            isLoggedIn = false   // Immediately returns user to Login
                        }
                    } message: {
                        Text("Are you sure you want to log out?")
                    }
                    .padding(.top, 10)

                } // end VStack
                .padding(24)
            }
        }
        .navigationTitle("Settings")
        .foregroundColor(.white)
    }
}
