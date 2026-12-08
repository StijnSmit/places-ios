//
//  PlacesUITestCase.swift
//  PlacesUITests
//
//  Created by Stijn Smit on 09/12/2026.
//

import XCTest

/// Base class for UI tests: launches Places with deterministic data and a fixed language.
@MainActor
class PlacesUITestCase: XCTestCase {
    let places = XCUIApplication()

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    /// Launches Places with the given `UI_TEST_LOCATIONS` scenario, in English so labels and decimal separators are fixed.
    func launchPlaces(locations scenario: String = "fixture") {
        places.launchArguments = ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        places.launchEnvironment["UI_TEST_LOCATIONS"] = scenario
        places.launch()
    }

    func locationRow(_ name: String) -> XCUIElement {
        places.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", name)).firstMatch
    }

    func openCustomLocationForm() {
        places.buttons["Custom Location"].tap()
        XCTAssertTrue(places.textFields["Latitude"].waitForExistence(timeout: 5))
    }

    func enterCoordinates(latitude: String, longitude: String) {
        for (label, text) in [("Latitude", latitude), ("Longitude", longitude)] {
            let field = places.textFields[label]
            field.tap()
            field.typeText(text)
        }
    }
}
