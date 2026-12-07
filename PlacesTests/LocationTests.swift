//
//  LocationTests.swift
//  PlacesTests
//
//  Created by Stijn Smit on 07/12/2026.
//

import Foundation
import Testing
@testable import Places

struct LocationTests {
    @Test func decodesLocationsIncludingOnesWithoutName() throws {
        let json = #"{"locations":[{"name":"Amsterdam","lat":52.3547498,"long":4.8339215},{"lat":40.4380638,"long":-3.7495758}]}"#
        let locations = try RemoteLocations.decode(Data(json.utf8))
        #expect(locations == [
            Location(name: "Amsterdam", latitude: 52.3547498, longitude: 4.8339215),
            Location(name: nil, latitude: 40.4380638, longitude: -3.7495758)
        ])
    }

    @Test func dropsLocationsWithOutOfRangeCoordinates() throws {
        let json = #"{"locations":[{"name":"Nowhere","lat":91,"long":0},{"name":"Null Island","lat":0,"long":0}]}"#
        let locations = try RemoteLocations.decode(Data(json.utf8))
        #expect(locations.map(\.name) == ["Null Island"])
    }

    @Test func malformedResponseThrows() {
        #expect(throws: (any Error).self) {
            try RemoteLocations.decode(Data("[]".utf8))
        }
    }

    @Test(arguments: [
        ("52.35", "4.83", 52.35, 4.83),
        ("52,35", "4,83", 52.35, 4.83),
        (" -90 ", "-180", -90, -180),
        ("90", "180", 90, 180)
    ])
    func parsesValidUserInput(latitudeText: String, longitudeText: String, latitude: Double, longitude: Double) {
        let location = Location(latitudeText: latitudeText, longitudeText: longitudeText)
        #expect(location == Location(name: nil, latitude: latitude, longitude: longitude))
    }

    @Test(arguments: [
        ("", ""),
        ("52.35", ""),
        ("abc", "4.83"),
        ("90.1", "4.83"),
        ("52.35", "-180.1"),
        ("nan", "4.83"),
        ("52.35", "inf")
    ])
    func rejectsInvalidUserInput(latitudeText: String, longitudeText: String) {
        #expect(Location(latitudeText: latitudeText, longitudeText: longitudeText) == nil)
    }
}
