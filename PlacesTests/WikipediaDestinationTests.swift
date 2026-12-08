//
//  WikipediaDestinationTests.swift
//  PlacesTests
//
//  Created by Stijn Smit on 07/12/2026.
//

import Foundation
import Testing
@testable import Places

struct WikipediaDeepLinkTests {
    /// The format is a contract with the Wikipedia app, which parses exactly this.
    @Test func placesLinkCarriesCoordinatesInTheFormatWikipediaExpects() {
        let madrid = Location(name: "Madrid", latitude: 40.4380638, longitude: -3.7495758)

        #expect(WikipediaDeepLink.places(at: madrid).absoluteString == "wikipedia://places?lat=40.4380638&lon=-3.7495758")
    }
}
