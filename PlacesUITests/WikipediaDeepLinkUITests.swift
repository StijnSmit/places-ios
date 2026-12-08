//
//  WikipediaDeepLinkUITests.swift
//  PlacesUITests
//
//  Created by Stijn Smit on 09/12/2026.
//

import XCTest

/// Proves the deep link works across both apps. Needs the modified Wikipedia app installed on the simulator.
final class WikipediaDeepLinkUITests: PlacesUITestCase {
    private let wikipedia = XCUIApplication(bundleIdentifier: "org.wikimedia.wikipedia")

    func testTappingALocationOpensWikipediaOnThePlacesTab() throws {
        wikipedia.terminate()
        launchPlaces()

        try tapAndExpectWikipedia { locationRow("Mumbai").tap() }

        assertPlacesTabIsShown()
    }

    func testCustomLocationOpensWikipediaOnThePlacesTab() throws {
        wikipedia.terminate()
        launchPlaces()
        openCustomLocationForm()
        enterCoordinates(latitude: "-33.8688", longitude: "151.2093")

        try tapAndExpectWikipedia { places.buttons["Open in Wikipedia"].tap() }

        assertPlacesTabIsShown()
    }

    func testOpensThePlacesTabWhenWikipediaIsAlreadyRunning() throws {
        wikipedia.terminate()
        wikipedia.launch()
        completeOnboarding()
        wikipedia.tabBars.buttons["Home"].tap()
        launchPlaces()

        try tapAndExpectWikipedia { locationRow("Mumbai").tap() }

        assertPlacesTabIsShown()
    }

    /// Runs the action that should open Wikipedia; skips instead of failing when the app is not installed.
    private func tapAndExpectWikipedia(_ action: () -> Void) throws {
        XCTAssertTrue(locationRow("Mumbai").waitForExistence(timeout: 10))
        action()
        let notInstalled = places.alerts["Wikipedia Could Not Be Opened"]
        if notInstalled.waitForExistence(timeout: 3) {
            throw XCTSkip("Install the modified Wikipedia app on this simulator first.")
        }
        XCTAssertTrue(wikipedia.wait(for: .runningForeground, timeout: 20))
        completeOnboarding()
    }

    /// A fresh install shows onboarding before Wikipedia handles the link; step through it if present.
    private func completeOnboarding() {
        while wikipedia.buttons["Next"].waitForExistence(timeout: 5) {
            wikipedia.buttons["Next"].tap()
        }
        let getStarted = wikipedia.buttons["Get started"]
        if getStarted.exists { getStarted.tap() }
    }

    /// The tab bar exposes the selected tab, so this fails if Wikipedia opened on any other tab.
    private func assertPlacesTabIsShown() {
        let placesTab = wikipedia.tabBars.buttons["Places"]
        XCTAssertTrue(placesTab.waitForExistence(timeout: 10))
        wait(for: [expectation(for: NSPredicate(format: "isSelected == true"), evaluatedWith: placesTab)], timeout: 10)
    }
}
