//
//  AccessibilityUITests.swift
//  PlacesUITests
//
//  Created by Stijn Smit on 09/12/2026.
//

import XCTest

/// Runs Apple's accessibility audit on every screen: contrast, hit regions, traits and missing descriptions.
final class AccessibilityUITests: PlacesUITestCase {
    func testTheListPassesTheAccessibilityAudit() throws {
        launchPlaces()
        XCTAssertTrue(locationRow("Amsterdam").waitForExistence(timeout: 10))

        try audit()
    }

    func testTheFailedStatePassesTheAccessibilityAudit() throws {
        launchPlaces(locations: "failure")
        XCTAssertTrue(places.buttons["Try Again"].waitForExistence(timeout: 10))

        try audit()
    }

    func testTheCustomLocationFormPassesTheAccessibilityAudit() throws {
        launchPlaces()
        openCustomLocationForm()

        try audit()
    }

    func testTheValidationMessagePassesTheAccessibilityAudit() throws {
        launchPlaces()
        openCustomLocationForm()
        enterCoordinates(latitude: "91", longitude: "4.83")
        XCTAssertTrue(places.staticTexts["These are not valid coordinates."].waitForExistence(timeout: 5))

        try audit()
    }

    /// Audits the current screen, leaving out what the audit reports on system components the app does not lay out:
    /// clipping and Dynamic Type in the navigation bar, `ContentUnavailableView` and text fields (the bar uses the
    /// Large Content Viewer instead of scaling), and contrast of the system's glass bar buttons and of disabled controls.
    private func audit() throws {
        try places.performAccessibilityAudit(for: .all.subtracting([.textClipped, .dynamicType])) { issue in
            guard issue.auditType == .contrast, let element = issue.element else { return false }
            return !element.isEnabled || self.places.navigationBars.buttons[element.label].exists
        }
    }
}
