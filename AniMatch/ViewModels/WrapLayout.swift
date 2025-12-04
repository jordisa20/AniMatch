//
//  WrapLayout.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/3/25.
//

import SwiftUI

struct WrapLayout<Data: RandomAccessCollection, Content: View>: View where Data.Element: Hashable {
    let items: Data
    let content: (Data.Element) -> Content
    
    @State private var totalHeight = CGFloat.zero
    
    var body: some View {
        VStack {
            GeometryReader { geometry in
                self.generateContent(in: geometry)
            }
        }
        .frame(height: totalHeight)
    }
    
    private func generateContent(in geometry: GeometryProxy) -> some View {
        var width = CGFloat.zero
        var height = CGFloat.zero
        
        return ZStack(alignment: .topLeading) {
            ForEach(items, id: \.self) { item in
                content(item)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 4)
                    .alignmentGuide(.leading) { dimension in
                        if abs(width - dimension.width) > geometry.size.width {
                            width = 0
                            height -= dimension.height
                        }
                        let result = width
                        if item == items.last { width = 0 }
                        width -= dimension.width
                        return result
                    }
                    .alignmentGuide(.top) { _ in height }
            }
        }
        .background(HeightReader(height: $totalHeight))
    }
}

struct HeightReader: View {
    @Binding var height: CGFloat
    
    var body: some View {
        GeometryReader { proxy -> Color in
            DispatchQueue.main.async {
                self.height = proxy.size.height
            }
            return Color.clear
        }
    }
}
