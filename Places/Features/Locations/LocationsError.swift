//
//  LocationsError.swift
//  Places
//
//  Created by Stijn Smit on 08/12/2026.
//

import Foundation

/// Problems the locations screen tells the user about in an alert.
enum LocationsError: LocalizedError {
    case refreshFailed
    case wikipediaUnavailable

    var errorDescription: String? {
        switch self {
        case .refreshFailed: String(localized: "Could Not Refresh Locations")
        case .wikipediaUnavailable: String(localized: "Wikipedia Could Not Be Opened")
        }
    }

    var recoverySuggestion: String? {
        switch self {
        case .refreshFailed: String(localized: "Check your connection and try again.")
        case .wikipediaUnavailable: String(localized: "Install the modified Wikipedia app and try again.")
        }
    }
}
