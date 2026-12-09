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
        XCTAssertTrue(places.buttons["Custom Location"].exists)

        // The fixture keeps failing, so a retry ends on the same message.
        places.buttons["Try Again"].tap()
        XCTAssertTrue(places.staticTexts["Could Not Load Locations"].waitForExistence(timeout: 10))
    }

    func testAnEmptyFeedSaysThereAreNoLocations() {
        launchPlaces(locations: "empty")

        XCTAssertTrue(places.staticTexts["No Locations"].waitForExistence(timeout: 10))
    }

    func testPullToRefreshKeepsTheLocations() {
        launchPlaces()
        XCTAssertTrue(locationRow("Amsterdam").waitForExistence(timeout: 10))

        locationRow("Amsterdam").press(forDuration: 0.1, thenDragTo: places.buttons["Custom Location"])

        XCTAssertTrue(locationRow("Amsterdam").waitForExistence(timeout: 10))
    }

    func testAlertsWhenWikipediaCannotBeOpened() {
        places.launchEnvironment["UI_TEST_WIKIPEDIA"] = "unavailable"
        launchPlaces()
        XCTAssertTrue(locationRow("Amsterdam").waitForExistence(timeout: 10))

        locationRow("Amsterdam").tap()

        let alert = places.alerts["Wikipedia Could Not Be Opened"]
        XCTAssertTrue(alert.waitForExistence(timeout: 5))
        XCTAssertTrue(alert.staticTexts["Install the modified Wikipedia app and try again."].exists)
        alert.buttons["OK"].tap()
        XCTAssertTrue(alert.waitForNonExistence(timeout: 5))
    }
}
