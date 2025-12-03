//
//  Color+Hex.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/2/25.
//

import SwiftUI

extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex.replacingOccurrences(of: "#", with: ""))
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)

        let r = Double((rgb >> 16) & 0xFF) / 255
        let g = Double((rgb >> 8) & 0xFF) / 255
        let b = Double(rgb & 0xFF) / 255

        self.init(red: r, green: g, blue: b)
    }

    func toHex() -> String {
        let uiColor = UIColor(self)
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        uiColor.getRed(&r, green: &g, blue: &b, alpha: nil)

        return String(format: "#%02lX%02lX%02lX",
            Int(r * 255),
            Int(g * 255),
            Int(b * 255)
        )
    }
}

extension Color {
    // still uses your stored hex for the accent
    static var aniAccent: Color {
        let hex = UserDefaults.standard.string(forKey: "accentColorHex") ?? "#A273FF"
        return Color(hex: hex)
    }

    // now follows the system color scheme (light/dark)
    static var aniBackground: Color {
        Color(UIColor.systemBackground)
    }

    static var aniPrimaryText: Color {
        Color(UIColor.label)
    }

    static var aniSecondaryText: Color {
        Color(UIColor.secondaryLabel)
    }
}

