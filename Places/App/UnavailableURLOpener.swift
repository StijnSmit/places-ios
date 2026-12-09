//
//  UnavailableURLOpener.swift
//  Places
//
//  Created by Stijn Smit on 09/12/2026.
//

import Foundation

#if DEBUG
/// Opens nothing, as if Wikipedia were not installed; lets a UI test reach the alert on a simulator that has it.
struct UnavailableURLOpener: URLOpener {
    /// Present only when a UI test asked for it through `UI_TEST_WIKIPEDIA`.
    init?(environment: [String: String]) {
        guard environment["UI_TEST_WIKIPEDIA"] == "unavailable" else { return nil }
    }

    func open(_ url: URL) async -> Bool {
        false
    }
}
#endif
