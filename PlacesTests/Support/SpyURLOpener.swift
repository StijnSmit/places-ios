//
//  SpyURLOpener.swift
//  PlacesTests
//
//  Created by Stijn Smit on 08/12/2026.
//

import Foundation
@testable import Places

final class SpyURLOpener: URLOpener {
    private(set) var openedURLs: [URL] = []
    private let canOpen: Bool

    init(canOpen: Bool = true) {
        self.canOpen = canOpen
    }

    func open(_ url: URL) async -> Bool {
        openedURLs.append(url)
        return canOpen
    }
}
