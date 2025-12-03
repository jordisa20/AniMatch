//
//  Typography.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/3/25.
//

import SwiftUI

struct AniFont {

    // MARK: - Titles
    static let title1 = Font.system(size: 28, weight: .bold)
    static let title2 = Font.system(size: 22, weight: .semibold)
    static let title3 = Font.system(size: 18, weight: .semibold)

    // MARK: - Body
    static let body = Font.system(size: 16)
    static let callout = Font.system(size: 15)
    static let caption = Font.system(size: 13, weight: .medium)

    // MARK: - Buttons
    static let buttonPrimary = Font.system(size: 17, weight: .semibold)
    static let buttonSecondary = Font.system(size: 15, weight: .medium)

    // MARK: - Aliases for convenience
    static let button = buttonPrimary   // used by AniButtonStyle
}
