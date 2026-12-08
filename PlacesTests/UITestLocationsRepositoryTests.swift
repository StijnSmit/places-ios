//
//  UITestLocationsRepositoryTests.swift
//  PlacesTests
//
//  Created by Stijn Smit on 09/12/2026.
//

import Foundation
import Testing
@testable import Places

struct UITestLocationsRepositoryTests {
    @Test func fixtureReturnsThreeLocationsIncludingOneWithoutName() async throws {
        let repository = try #require(UITestLocationsRepository(environment: ["UI_TEST_LOCATIONS": "fixture"]))

        let locations = try await repository.locations()

        #expect(locations == [
            .amsterdam,
            .mumbai,
            Location(name: nil, latitude: 40.4380638, longitude: -3.7495758)
        ])
    }

    @Test func failureThrowsNotConnectedToInternet() async throws {
        let repository = try #require(UITestLocationsRepository(environment: ["UI_TEST_LOCATIONS": "failure"]))

        await #expect(throws: URLError.self) {
            try await repository.locations()
        }
    }

    @Test func isAbsentWithoutTheVariableOrWithAnotherValue() {
        #expect(UITestLocationsRepository(environment: [:]) == nil)
        #expect(UITestLocationsRepository(environment: ["UI_TEST_LOCATIONS": "other"]) == nil)
    }
}
