//
//  Anime.swift
//  AniMatch
//
//  Created by Jordan Johnson on 11/30/25.
//
import Foundation

struct Anime: Identifiable, Hashable {
    let id: UUID = UUID()
    let title: String
    let image: String               // poster asset name
    let genres: [String]
    let synopsis: String
}




