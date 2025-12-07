//
//  CachedAsyncImage.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/7/25.
//

import SwiftUI

/// A cached AsyncImage with retry logic and better error handling
/// Drop-in replacement for AsyncImage with caching
struct CachedAsyncImage<Content: View, Placeholder: View>: View {
    let url: URL?
    let content: (Image) -> Content
    let placeholder: () -> Placeholder
    
    @State private var image: UIImage?
    @State private var isLoading = true
    @State private var hasFailed = false
    @State private var retryCount = 0
    private let maxRetries = 2
    
    init(
        url: URL?,
        @ViewBuilder content: @escaping (Image) -> Content,
        @ViewBuilder placeholder: @escaping () -> Placeholder
    ) {
        self.url = url
        self.content = content
        self.placeholder = placeholder
    }
    
    var body: some View {
        Group {
            if let image = image {
                content(Image(uiImage: image))
            } else if isLoading {
                placeholder()
                    .onAppear {
                        loadImage()
                    }
            } else if hasFailed {
                placeholder()
                    .onTapGesture {
                        // Retry on tap
                        retryLoad()
                    }
            } else {
                placeholder()
            }
        }
        .onAppear {
            if image == nil && !isLoading {
                loadImage()
            }
        }
    }
    
    private func loadImage() {
        guard let url = url else {
            isLoading = false
            hasFailed = true
            return
        }
        
        // Check cache first
        if let cachedImage = ImageCache.shared.get(for: url) {
            self.image = cachedImage
            self.isLoading = false
            return
        }
        
        isLoading = true
        hasFailed = false
        
        // Load from network with proper cache policy
        var request = URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: 15)
        request.setValue("image/*", forHTTPHeaderField: "Accept")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Image load error for \(url.absoluteString): \(error.localizedDescription)")
                    if retryCount < maxRetries {
                        retryCount += 1
                        // Retry after a short delay
                        DispatchQueue.main.asyncAfter(deadline: .now() + Double(retryCount) * 0.5) {
                            loadImage()
                        }
                    } else {
                        self.isLoading = false
                        self.hasFailed = true
                    }
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse,
                      (200...299).contains(httpResponse.statusCode),
                      let data = data,
                      let uiImage = UIImage(data: data) else {
                    self.isLoading = false
                    self.hasFailed = true
                    return
                }
                
                // Cache the image
                ImageCache.shared.set(uiImage, for: url)
                
                self.image = uiImage
                self.isLoading = false
                self.hasFailed = false
                self.retryCount = 0
            }
        }.resume()
    }
    
    private func retryLoad() {
        retryCount = 0
        hasFailed = false
        isLoading = true
        image = nil
        loadImage()
    }
}

// MARK: - Image Cache
class ImageCache {
    static let shared = ImageCache()
    private let cache = NSCache<NSURL, UIImage>()
    
    private init() {
        cache.countLimit = 200
        cache.totalCostLimit = 100 * 1024 * 1024 // 100MB
    }
    
    func get(for url: URL) -> UIImage? {
        return cache.object(forKey: url as NSURL)
    }
    
    func set(_ image: UIImage, for url: URL) {
        cache.setObject(image, forKey: url as NSURL)
    }
    
    func clear() {
        cache.removeAllObjects()
    }
}

