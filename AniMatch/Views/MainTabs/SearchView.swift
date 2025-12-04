//
//  SearchView.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/4/25.
//

import SwiftUI

struct SearchView: View {
    @State private var query: String = ""
    @State private var results: [Anime] = []
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    @State private var selectedAnime: Anime? = nil
    
    var body: some View {
        ZStack {
            Color.aniBackground.ignoresSafeArea()
            
            VStack(spacing: 16) {
                
                // SEARCH BAR
                HStack {
                    TextField("Search for an anime…", text: $query)
                        .textInputAutocapitalization(.never)
                        .disableAutocorrection(true)
                        .padding(10)
                        .background(Color.aniCardBackground)
                        .cornerRadius(10)
                        .onSubmit {
                            Task { await performSearch() }
                        }
                    
                    if !query.isEmpty {
                        Button {
                            query = ""
                            results = []
                            errorMessage = nil
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(Color.aniSecondaryText)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                
                if isLoading {
                    Spacer()
                    ProgressView("Searching…")
                        .foregroundColor(Color.aniPrimaryText)
                    Spacer()
                } else if let error = errorMessage {
                    Spacer()
                    VStack(spacing: 8) {
                        Text("Oops")
                            .font(.title2.bold())
                            .foregroundColor(.red)
                        Text(error)
                            .multilineTextAlignment(.center)
                            .foregroundColor(Color.aniSecondaryText)
                    }
                    .padding(.horizontal, 24)
                    Spacer()
                } else if results.isEmpty {
                    Spacer()
                    VStack(spacing: 8) {
                        Text("Search Anime")
                            .font(.title2.bold())
                            .foregroundColor(Color.aniPrimaryText)
                        Text("Use the search bar above to find anime by title.")
                            .multilineTextAlignment(.center)
                            .foregroundColor(Color.aniSecondaryText)
                    }
                    .padding(.horizontal, 24)
                    Spacer()
                } else {
                    // LIST VIEW OF RESULTS
                    List {
                        ForEach(results) { anime in
                            Button {
                                selectedAnime = anime
                            } label: {
                                HStack(spacing: 12) {
                                    SearchPosterView(imageUrl: anime.imageUrl)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(anime.title)
                                            .font(.headline)
                                            .foregroundColor(Color.aniPrimaryText)
                                        
                                        if let genres = anime.genres, !genres.isEmpty {
                                            Text(genres.joined(separator: " • "))
                                                .font(.caption)
                                                .foregroundColor(Color.aniSecondaryText)
                                                .lineLimit(1)
                                        }
                                    }
                                    
                                    Spacer()
                                }
                                .padding(.vertical, 4)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .listStyle(.plain)
                }
            }
        }
        .navigationTitle("Search")
        .navigationBarTitleDisplayMode(.large)
        .navigationDestination(item: $selectedAnime) { anime in
            AnimeDetailView(
                anime: anime,
                origin: .home,          // or .watchlist, but coming from search
                currentStep: .constant(0)
            )
        }
    }
    
    // MARK: - Run Search
    private func performSearch() async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            errorMessage = "Please enter a search term."
            results = []
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await JikanService.shared.searchAnime(query: trimmed)
            results = response.data.map { Anime.fromJikan($0) }
        } catch {
            errorMessage = "Failed to fetch search results.\n\(error.localizedDescription)"
        }
        
        isLoading = false
    }
}

// MARK: - Row Poster
struct SearchPosterView: View {
    let imageUrl: String

    var body: some View {
        ZStack {
            if let url = URL(string: imageUrl) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let img):
                        img.resizable()
                            .scaledToFill()
                    case .failure(_):
                        placeholder
                    case .empty:
                        ProgressView()
                    @unknown default:
                        placeholder
                    }
                }
            } else if let uiImage = UIImage(named: imageUrl) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                placeholder
            }
        }
        .frame(width: 60, height: 90)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var placeholder: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.25))
            .overlay(
                Text("No\nImage")
                    .font(.caption2)
                    .multilineTextAlignment(.center)
                    .foregroundColor(Color.aniSecondaryText)
            )
    }
}

#Preview {
    NavigationStack {
        SearchView()
    }
}
