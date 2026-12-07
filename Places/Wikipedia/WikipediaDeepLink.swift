//
//  WikipediaDeepLink.swift
//  Places
//
//  Created by Stijn Smit on 07/12/2026.
//

import Foundation

enum WikipediaDeepLink {
    /// `wikipedia://places?lat=..&lon=..`, handled by the modified Wikipedia app.
    static func places(at location: Location) -> URL {
        var components = URLComponents()
        components.scheme = "wikipedia"
        components.host = "places"
        components.queryItems = [
            // String(Double) is locale-independent, unlike formatted().
            URLQueryItem(name: "lat", value: String(location.latitude)),
            URLQueryItem(name: "lon", value: String(location.longitude))
        ]
        // Scheme, host and numeric query items always form a valid URL.
        return components.url!
    }
}
