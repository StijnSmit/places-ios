//
//  Location+WikipediaOpenable.swift
//  Places
//
//  Created by Stijn Smit on 08/12/2026.
//

extension Location: WikipediaOpenable {
    var wikipediaDestination: WikipediaDestination {
        .places(latitude: latitude, longitude: longitude)
    }
}
