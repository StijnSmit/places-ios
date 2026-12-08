//
//  RemoteLocationsRepositoryTests.swift
//  PlacesTests
//
//  Created by Stijn Smit on 08/12/2026.
//

import Foundation
import Testing
@testable import Places

struct RemoteLocationsRepositoryTests {
    private func repository(answering body: String, path: String = #function) -> RemoteLocationsRepository {
        let url = URL(string: "https://locations.test/")!.appending(path: path)
        StubURLProtocol.stub(url, body: body)
        return RemoteLocationsRepository(client: HTTPClient(session: StubURLProtocol.session), url: url)
    }

    @Test func readsTheFeedFormatIncludingLocationsWithoutName() async throws {
        let repository = repository(answering: """
            {"locations": [
                {"name": "Amsterdam", "lat": 52.3547498, "long": 4.8339215},
                {"lat": 40.4380638, "long": -3.7495758}
            ]}
            """)

        let locations = try await repository.locations()

        #expect(locations == [.amsterdam, Location(name: nil, latitude: 40.4380638, longitude: -3.7495758)])
    }

    @Test func dropsLocationsWithOutOfRangeCoordinates() async throws {
        let repository = repository(answering: """
            {"locations": [
                {"name": "Too far north", "lat": 91, "long": 0},
                {"name": "Null Island", "lat": 0, "long": 0},
                {"name": "Too far east", "lat": 0, "long": 181}
            ]}
            """)

        let locations = try await repository.locations()

        #expect(locations.map(\.name) == ["Null Island"])
    }

    @Test func pointsAtTheAssignmentFeedByDefault() {
        #expect(RemoteLocationsRepository.feedURL.absoluteString
            == "https://raw.githubusercontent.com/abnamrocoesd/assignment-ios/main/locations.json")
    }
}
