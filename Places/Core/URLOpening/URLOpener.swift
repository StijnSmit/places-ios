//
//  URLOpener.swift
//  Places
//
//  Created by Stijn Smit on 08/12/2026.
//

import Foundation

/// Hands a URL to the system, so another app can open it.
@MainActor
protocol URLOpener {
    /// - Returns: `false` when no installed app can open the URL.
    func open(_ url: URL) async -> Bool
}
