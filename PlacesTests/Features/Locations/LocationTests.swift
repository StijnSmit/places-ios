//
//  LocationTests.swift
//  PlacesTests
//
//  Created by Stijn Smit on 07/12/2026.
//

import Testing
@testable import Places

struct LocationTests {
    @Test(arguments: [(-90.0, -180.0), (90.0, 180.0), (0.0, 0.0)])
    func coordinatesOnAndWithinTheBoundsAreValid(latitude: Double, longitude: Double) {
        #expect(Location(name: nil, latitude: latitude, longitude: longitude).isValid)
    }

    @Test(arguments: [(-90.1, 0.0), (90.1, 0.0), (0.0, -180.1), (0.0, 180.1), (Double.nan, 0.0), (0.0, Double.infinity)])
    func coordinatesOutsideTheBoundsAreInvalid(latitude: Double, longitude: Double) {
        #expect(!Location(name: nil, latitude: latitude, longitude: longitude).isValid)
    }

    @Test(arguments: [
        ("52.35", "4.83", 52.35, 4.83),
        ("52,35", "4,83", 52.35, 4.83), // decimal comma, as typed on a Dutch keyboard
        (" -90 ", "-180", -90, -180)
    ])
    func parsesUserInput(latitudeText: String, longitudeText: String, latitude: Double, longitude: Double) {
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
    func rejectsUserInputThatIsNotACoordinate(latitudeText: String, longitudeText: String) {
        #expect(Location(latitudeText: latitudeText, longitudeText: longitudeText) == nil)
    }

    @Test func opensInWikipediaAtItsOwnCoordinates() {
        let location = Location(name: "Madrid", latitude: 40.4380638, longitude: -3.7495758)

        #expect(location.wikipediaDestination == .places(latitude: 40.4380638, longitude: -3.7495758))
    }
}
