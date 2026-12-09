//
//  Location.swift
//  Places
//
//  Created by Stijn Smit on 07/12/2026.
//

import Foundation

/// A point on Earth, from the locations feed or entered by the user.
struct Location: Decodable, Equatable, Sendable {
    static let latitudeRange = -90.0...90.0
    static let longitudeRange = -180.0...180.0

    let name: String?
    let latitude: Double
    let longitude: Double

    enum CodingKeys: String, CodingKey {
        case name
        case latitude = "lat"
        case longitude = "long"
    }

    var isValid: Bool {
        Self.latitudeRange.contains(latitude) && Self.longitudeRange.contains(longitude)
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
        // Double("nan") and Double("inf") succeed; the range check in `isValid` rejects them.
        Double(text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: "."))
    }
}
