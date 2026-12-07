//
//  WikipediaDeepLinkTests.swift
//  PlacesTests
//
//  Created by Stijn Smit on 07/12/2026.
//

import Foundation
import Testing
@testable import Places

struct WikipediaDeepLinkTests {
    @Test func buildsPlacesURLWithCoordinates() {
        let url = WikipediaDeepLink.places(at: Location(name: "Madrid", latitude: 40.4380638, longitude: -3.7495758))
        #expect(url.absoluteString == "wikipedia://places?lat=40.4380638&lon=-3.7495758")
    }
}
