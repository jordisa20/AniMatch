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
    static var aniAccent: Color {
        let hex = UserDefaults.standard.string(forKey: "accentColorHex") ?? "#A273FF"
        return Color(hex: hex)
    }

    static var aniBackground: Color {
        let isDark = UserDefaults.standard.bool(forKey: "isDarkMode")
        return isDark ? .black : .white
    }

    static var aniPrimaryText: Color {
        let isDark = UserDefaults.standard.bool(forKey: "isDarkMode")
        return isDark ? .white : .black
    }

    static var aniSecondaryText: Color {
        let isDark = UserDefaults.standard.bool(forKey: "isDarkMode")
        return isDark ? Color.white.opacity(0.7) : Color.black.opacity(0.7)
    }
}

