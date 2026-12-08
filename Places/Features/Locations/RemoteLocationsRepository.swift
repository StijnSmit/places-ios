//
//  RemoteLocationsRepository.swift
//  Places
//
//  Created by Stijn Smit on 08/12/2026.
//

import Foundation

struct RemoteLocationsRepository: LocationsRepository {
    static let feedURL = URL(string: "https://raw.githubusercontent.com/abnamrocoesd/assignment-ios/main/locations.json")!

    private let client: any HTTPClient
    private let url: URL

    init(client: any HTTPClient = URLSessionHTTPClient(), url: URL = feedURL) {
        self.client = client
        self.url = url
    }

    /// Drops locations with out-of-range coordinates, so one bad entry does not hide the rest.
    func locations() async throws -> [Location] {
        try await client.get(Feed.self, from: url).locations.filter(\.isValid)
    }

    private struct Feed: Decodable {
        let locations: [Location]
    }
}
