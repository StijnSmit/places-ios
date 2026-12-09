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

    func testAFailedLoadCanBeRetried() {
        launchPlaces(locations: "failureThenFixture")
        XCTAssertTrue(places.staticTexts["Could Not Load Locations"].waitForExistence(timeout: 10))
        XCTAssertTrue(places.buttons["Custom Location"].exists)

        places.buttons["Try Again"].tap()

        XCTAssertTrue(locationRow("Amsterdam").waitForExistence(timeout: 10))
    }

    func testAnEmptyFeedSaysThereAreNoLocations() {
        launchPlaces(locations: "empty")

        XCTAssertTrue(places.staticTexts["No Locations"].waitForExistence(timeout: 10))
    }

    func testAFailedPullToRefreshAlertsAndKeepsTheLocations() {
        launchPlaces(locations: "fixtureThenFailure")
        XCTAssertTrue(locationRow("Amsterdam").waitForExistence(timeout: 10))

        locationRow("Amsterdam").press(forDuration: 0.1, thenDragTo: places.buttons["Custom Location"])

        dismissAlert("Could Not Refresh Locations", advice: "Check your connection and try again.")
        XCTAssertTrue(locationRow("Amsterdam").exists)
    }

    func testAlertsWhenWikipediaCannotBeOpened() {
        launchPlaces(wikipediaInstalled: false)
        XCTAssertTrue(locationRow("Amsterdam").waitForExistence(timeout: 10))

        locationRow("Amsterdam").tap()

        dismissAlert("Wikipedia Could Not Be Opened", advice: "Install the modified Wikipedia app and try again.")
    }
}
