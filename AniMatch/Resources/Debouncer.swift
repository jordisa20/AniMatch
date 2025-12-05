//
//  Debouncer.swift
//  AniMatch
//
//  Created by Jordan Johnson on 12/4/25.
//

import Foundation
import Combine

class Debouncer: ObservableObject {
    @Published var text: String = ""
    @Published var debouncedText: String = ""

    private var cancellables = Set<AnyCancellable>()

    init(delay: Double = 0.4) {
        $text
            .debounce(for: .seconds(delay), scheduler: RunLoop.main)  // ← RunLoop now found
            .removeDuplicates()
            .sink { [weak self] value in
                self?.debouncedText = value
            }
            .store(in: &cancellables)
    }
}
