//
//  WikipediaDestinationTests.swift
//  PlacesTests
//
//  Created by Stijn Smit on 07/12/2026.
//

import Foundation
import Testing
@testable import Places

struct WikipediaDestinationTests {
    /// The format is a contract with the Wikipedia app, which parses exactly this.
    @Test func placesURLCarriesCoordinatesInTheFormatWikipediaExpects() {
        let destination = WikipediaDestination.places(latitude: 40.4380638, longitude: -3.7495758)

        #expect(destination.url.absoluteString == "wikipedia://places?lat=40.4380638&lon=-3.7495758")
    }
}
