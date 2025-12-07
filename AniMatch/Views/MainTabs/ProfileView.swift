//
//  ProfileView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//

import SwiftUI
import FirebaseAuth

struct ProfileView: View {
    @Binding var isLoggedIn: Bool
    
    @EnvironmentObject var watchlistModel: WatchlistModel
    @AppStorage("username") private var username: String = "Guest"
    @AppStorage("avatarImageData") private var avatarImageData: Data?   // persisted avatar
    
    @State private var showImageSourceSheet = false
    @State private var showImagePicker = false
    @State private var imagePickerSource: UIImagePickerController.SourceType = .photoLibrary
    @State private var avatarImage: UIImage? = nil
    @State private var showLogoutConfirm = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.aniBackground.ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 32) {
                        
                        // LOGO
                        Image("Logo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 100)
                            .padding(.top, 8)
                        
                        // AVATAR + USERNAME
                        VStack(spacing: 12) {
                            Button {
                                showImageSourceSheet = true
                            } label: {
                                ZStack {
                                    // Option C: neutral circle + accent text or avatar
                                    Circle()
                                        .fill(Color.aniCardBackground)
                                        .frame(width: 110, height: 110)
                                    
                                    if let avatarImage {
                                        Image(uiImage: avatarImage)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 110, height: 110)
                                            .clipShape(Circle())
                                    } else {
                                        Text(initials(from: username))
                                            .font(.system(size: 32, weight: .semibold))
                                            .foregroundColor(Color.aniAccent)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                            
                            Text(username.isEmpty ? "Guest" : username)
                                .font(.title2.bold())
                                .foregroundColor(Color.aniPrimaryText)
                        }
                        
                        // STATS AREA (unchanged, but uses aniCardBackground)
                        HStack(spacing: 16) {
                            statCard(label: "Watching", value: watchlistModel.watchlist.count)
                            statCard(label: "Completed", value: watchlistModel.completed.count)
                            statCard(label: "Total", value: watchlistModel.watchlist.count + watchlistModel.completed.count)
                        }
                        .padding(.horizontal, 20)
                        
                        // BUTTONS: Settings + Logout
                        VStack(spacing: 16) {
                            NavigationLink {
                                SettingsView(isLoggedIn: $isLoggedIn)
                            } label: {
                                Text("Settings")
                                    .font(.system(size: 17, weight: .semibold))
                                    .frame(maxWidth: .infinity, minHeight: 50)
                                    .foregroundColor(Color.aniPrimaryText)
                                    .background(Color.aniCardBackground)
                                    .cornerRadius(14)
                            }
                            
                            Button(role: .destructive) {
                                showLogoutConfirm = true
                            } label: {
                                Text("Log Out")
                                    .font(.system(size: 17, weight: .semibold))
                                    .frame(maxWidth: .infinity, minHeight: 50)
                                    .foregroundColor(.white)
                                    .background(Color.red.opacity(0.85))
                                    .cornerRadius(14)
                            }
                            .alert("Log Out?", isPresented: $showLogoutConfirm) {
                                Button("Cancel", role: .cancel) {}
                                
                                Button("Log Out", role: .destructive) {
                                    do {
                                        try Auth.auth().signOut()
                                        
                                        // Clear user-specific data
                                        UserDefaults.standard.removeObject(forKey: "username")
                                        UserDefaults.standard.removeObject(forKey: "avatarImageData")
                                        
                                        // Mark that user explicitly logged out
                                        UserDefaults.standard.set(true, forKey: "hasExplicitlyLoggedOut")
                                        
                                    } catch {
                                        print("Firebase Sign-Out Error:", error.localizedDescription)
                                    }
                                    isLoggedIn = false   // return to login screen
                                }
                            } message: {
                                Text("Are you sure you want to log out?")
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        Spacer(minLength: 40)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .principal) { EmptyView() } }
            .onAppear {
                loadAvatarFromStorage()
            }
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(sourceType: imagePickerSource, selectedImage: $avatarImage)
                    .onDisappear {
                        saveAvatarToStorage()
                    }
            }
            .actionSheet(isPresented: $showImageSourceSheet) {
                ActionSheet(
                    title: Text("Update Avatar"),
                    message: nil,
                    buttons: [
                        .default(Text("Choose from Library")) {
                            imagePickerSource = .photoLibrary
                            showImagePicker = true
                        },
                        .default(Text("Use Camera")) {
                            imagePickerSource = .camera
                            showImagePicker = true
                        },
                        .destructive(Text("Remove Photo")) {
                            avatarImage = nil
                            avatarImageData = nil
                        },
                        .cancel()
                    ]
                )
            }
        }
    }
    
    // MARK: - Helpers
    
    private func initials(from name: String) -> String {
        let parts = name.split(separator: " ")
        if parts.count >= 2 {
            return "\(parts[0].first ?? "A")\(parts[1].first ?? "A")"
        } else if let first = name.first {
            return String(first).uppercased()
        } else {
            return "A"
        }
    }
    
    private func statCard(label: String, value: Int) -> some View {
        VStack(spacing: 6) {
            Text("\(value)")
                .font(.title2.bold())
                .foregroundColor(Color.aniPrimaryText)
            
            Text(label)
                .font(AniFont.caption)
                .foregroundColor(Color.aniSecondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.aniCardBackground)
        .cornerRadius(14)
    }
    
    private func loadAvatarFromStorage() {
        if let data = avatarImageData, let image = UIImage(data: data) {
            avatarImage = image
        }
    }
    
    private func saveAvatarToStorage() {
        guard let avatarImage,
              let data = avatarImage.jpegData(compressionQuality: 0.8) else { return }
        avatarImageData = data
    }
}

#Preview {
    ProfileView(isLoggedIn: .constant(true))
        .environmentObject(WatchlistModel())
}
