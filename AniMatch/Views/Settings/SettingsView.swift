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

    @AppStorage("isDarkMode") private var isDarkMode = false
    @AppStorage("accentColor") private var accentColorName: String = "AccentPurple"

    let accentColors = ["AccentPurple", "AccentBlue", "AccentPink"]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color("GradientTop"), Color("GradientBottom")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {

                    // Appearance
                    VStack(alignment: .leading, spacing: 16) {

                        Text("Appearance")
                            .font(.title2.bold())
                            .foregroundColor(.white)

                        Toggle("Dark Mode", isOn: $isDarkMode)
                            .toggleStyle(SwitchToggleStyle(tint: Color(accentColorName)))
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.white.opacity(0.15))
                            .cornerRadius(12)

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Accent Color")
                                .foregroundColor(.white.opacity(0.8))

                            HStack(spacing: 14) {
                                ForEach(accentColors, id: \.self) { color in
                                    Circle()
                                        .fill(Color(color))
                                        .frame(width: 34, height: 34)
                                        .overlay(
                                            Circle()
                                                .stroke(Color.white.opacity(accentColorName == color ? 1 : 0), lineWidth: 2)
                                        )
                                        .onTapGesture {
                                            accentColorName = color
                                        }
                                }
                            }
                        }
                        .padding()
                        .background(Color.white.opacity(0.15))
                        .cornerRadius(12)
                    }

                    Button(role: .destructive) {
                        isLoggedIn = false
                        dismiss()
                    } label: {
                        Text("Log Out")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red.opacity(0.9))
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                    .padding(.top, 20)
                }
                .padding(24)
            }
        }
        .navigationTitle("Settings")
        .foregroundColor(.white)
    }
}
