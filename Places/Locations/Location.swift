//
//  Location.swift
//  Places
//
//  Created by Stijn Smit on 07/12/2026.
//

import Foundation

struct Location: Decodable, Hashable, Sendable {
    let name: String?
    let latitude: Double
    let longitude: Double

    enum CodingKeys: String, CodingKey {
        case name
        case latitude = "lat"
        case longitude = "long"
    }

    var isValid: Bool {
        (-90...90).contains(latitude) && (-180...180).contains(longitude)
    }
}

extension Location {
    /// Creates a location from user-entered text. Accepts both "." and "," as decimal separator.
    init?(latitudeText: String, longitudeText: String) {
        guard let latitude = Self.coordinate(from: latitudeText),
              let longitude = Self.coordinate(from: longitudeText) else {
            return nil
        }
        self.init(name: nil, latitude: latitude, longitude: longitude)
        guard isValid else { return nil }
    }

    private static func coordinate(from text: String) -> Double? {
        let normalized = text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
        // Double("nan") and Double("inf") succeed, and are not coordinates.
        guard let value = Double(normalized), value.isFinite else { return nil }
        return value
    }
}
