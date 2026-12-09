//
//  RemoteLocationsRepository.swift
//  Places
//
//  Created by Stijn Smit on 08/12/2026.
//

import Foundation

struct RemoteLocationsRepository: LocationsRepository {
    private static let feedURL = URL(string: "https://raw.githubusercontent.com/abnamrocoesd/assignment-ios/main/locations.json")!

    private let client: any HTTPClient

    init(client: any HTTPClient = URLSessionHTTPClient()) {
        self.client = client
    }

    /// Drops locations with out-of-range coordinates, so one bad entry does not hide the rest.
    func locations() async throws -> [Location] {
        try await client.get(Feed.self, from: Self.feedURL).locations.filter(\.isValid)
    }

    private struct Feed: Decodable {
        let locations: [Location]
    }
}
