//
//  Color+Hex.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/2/25.
//

import SwiftUI

// -------------------------------------------------------
// MARK: - HEX Support
// -------------------------------------------------------
extension Color {

    init(hexValue: String) {
        let cleaned = hexValue.replacingOccurrences(of: "#", with: "")
        var rgb: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&rgb)

        let r = Double((rgb >> 16) & 0xFF) / 255
        let g = Double((rgb >> 8) & 0xFF) / 255
        let b = Double(rgb & 0xFF) / 255

        self.init(red: r, green: g, blue: b)
    }

    func toHex() -> String {
        let uiColor = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0
        uiColor.getRed(&r, green: &g, blue: &b, alpha: nil)

        return String(format: "#%02lX%02lX%02lX",
            Int(r * 255), Int(g * 255), Int(b * 255)
        )
    }
}

// -------------------------------------------------------
// MARK: - AniMatch Theme System
// -------------------------------------------------------
extension Color {

    // ---------------------------------------------------
    // MARK: Accent (User Customizable)
    // Default purple comes from your Figma (#6C4DFF)
    // ---------------------------------------------------
    static var aniAccent: Color {
        let hex = UserDefaults.standard.string(forKey: "accentColorHex") ?? "#6C4DFF"
        return Color(hexValue: hex)
    }

    // ---------------------------------------------------
    // MARK: Backgrounds
    // systemBackground = white (light), black (dark)
    // secondarySystemBackground = gray (light), dark gray (dark)
    // ---------------------------------------------------
    static var aniBackground: Color {
        Color(UIColor.systemBackground)
    }

    static var aniCardBackground: Color {
        Color(UIColor.secondarySystemBackground)
    }

    // ---------------------------------------------------
    // MARK: Text
    // These automatically flip in dark mode
    // ---------------------------------------------------
    static var aniPrimaryText: Color {
        Color(UIColor.label)
    }

    static var aniSecondaryText: Color {
        Color(UIColor.secondaryLabel)
    }
}

