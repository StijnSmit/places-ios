//
//  CustomLocationUITests.swift
//  PlacesUITests
//
//  Created by Stijn Smit on 09/12/2026.
//

import XCTest

final class CustomLocationUITests: PlacesUITestCase {
    func testOpenInWikipediaIsDisabledUntilTheCoordinatesAreValid() {
        launchPlaces()
        openCustomLocationForm()
        let open = places.buttons["Open in Wikipedia"]
        XCTAssertFalse(open.isEnabled)

        enterCoordinates(latitude: "91", longitude: "4.83")
        XCTAssertTrue(places.staticTexts["These are not valid coordinates."].waitForExistence(timeout: 5))
        XCTAssertFalse(open.isEnabled)

        let latitude = places.textFields["Latitude"]
        latitude.tap()
        latitude.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 2) + "52.35")
        XCTAssertTrue(open.isEnabled)
    }

    func testAlertsOnTheListWhenWikipediaCannotBeOpened() {
        launchPlaces(wikipediaInstalled: false)
        openCustomLocationForm()
        enterCoordinates(latitude: "52.35", longitude: "4.83")

        places.buttons["Open in Wikipedia"].tap()

        dismissAlert("Wikipedia Could Not Be Opened", advice: "Install the modified Wikipedia app and try again.")
        XCTAssertTrue(locationRow("Amsterdam").exists)
    }

    func testCancelDismissesTheForm() {
        launchPlaces()
        openCustomLocationForm()

        places.buttons["Cancel"].tap()

        XCTAssertTrue(locationRow("Amsterdam").waitForExistence(timeout: 5))
        XCTAssertFalse(places.textFields["Latitude"].exists)
    }
}
