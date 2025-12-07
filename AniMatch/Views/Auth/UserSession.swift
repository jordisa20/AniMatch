//
//  UserSession.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/7/25.
//

import Foundation
import UIKit

final class UserSession: ObservableObject {
    static let shared = UserSession()

    @Published var username: String = ""
    @Published var avatarImageData: Data? = nil

    func reset() {
        username = ""
        avatarImageData = nil
    }
}
