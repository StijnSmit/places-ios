//
//  LocationsUITests.swift
//  PlacesUITests
//
//  Created by Stijn Smit on 09/12/2026.
//

import XCTest

final class LocationsUITests: PlacesUITestCase {
    func testShowsTheLocationsFromTheFeed() {
        launchPlaces()

        XCTAssertTrue(locationRow("Amsterdam").waitForExistence(timeout: 10))
        XCTAssertTrue(places.staticTexts["Places"].exists)
        XCTAssertTrue(places.buttons["Custom Location"].exists)
        XCTAssertTrue(locationRow("Mumbai").exists)
        XCTAssertTrue(locationRow("Unnamed Location").exists)
    }

    func testFailedLoadOffersARetry() {
        launchPlaces(locations: "failure")

        XCTAssertTrue(places.staticTexts["Could Not Load Locations"].waitForExistence(timeout: 10))
        XCTAssertTrue(places.buttons["Try Again"].exists)
        XCTAssertTrue(places.buttons["Custom Location"].exists)
    }
}
