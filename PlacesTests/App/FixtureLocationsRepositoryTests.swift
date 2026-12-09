//
//  FixtureLocationsRepositoryTests.swift
//  PlacesTests
//
//  Created by Stijn Smit on 09/12/2026.
//

import Foundation
import Testing
@testable import Places

/// The app falls back to the real feed when this returns nil, so that decision is what is tested here.
struct FixtureLocationsRepositoryTests {
    @Test func isPresentWhenTheEnvironmentNamesAScenario() {
        #expect(FixtureLocationsRepository(environment: ["UI_TEST_LOCATIONS": "fixture"]) != nil)
    }

    @Test func isAbsentWithoutTheVariableOrWithAnUnknownScenario() {
        #expect(FixtureLocationsRepository(environment: [:]) == nil)
        #expect(FixtureLocationsRepository(environment: ["UI_TEST_LOCATIONS": "other"]) == nil)
    }
}
