//
//  WikipediaDestination.swift
//  Places
//
//  Created by Stijn Smit on 08/12/2026.
//

import Foundation

/// A place inside the modified Wikipedia app that a deep link can open.
/// Supporting a new destination means adding a case and its URL here; nothing else changes.
enum WikipediaDestination: Equatable, Sendable {
    /// The Places tab, centered on a coordinate.
    case places(latitude: Double, longitude: Double)

    /// `wikipedia://places?lat=..&lon=..` for `.places`.
    var url: URL {
        let host: String
        let queryItems: [URLQueryItem]
        switch self {
        case let .places(latitude, longitude):
            host = "places"
            queryItems = [
                // String(Double) is locale-independent, unlike formatted().
                URLQueryItem(name: "lat", value: String(latitude)),
                URLQueryItem(name: "lon", value: String(longitude))
            ]
        }
        var components = URLComponents()
        components.scheme = "wikipedia"
        components.host = host
        components.queryItems = queryItems
        // Scheme, host and numeric query items always form a valid URL.
        return components.url!
    }
}
