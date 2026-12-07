//
//  RemoteLocations.swift
//  Places
//
//  Created by Stijn Smit on 07/12/2026.
//

import Foundation

enum RemoteLocations {
    private static let url = URL(string: "https://raw.githubusercontent.com/abnamrocoesd/assignment-ios/main/locations.json")!

    static func fetch() async throws -> [Location] {
        let (data, response) = try await URLSession.shared.data(from: url)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        return try decode(data)
    }

    /// Drops locations with out-of-range coordinates, so one bad entry does not hide the rest.
    static func decode(_ data: Data) throws -> [Location] {
        try JSONDecoder().decode(Response.self, from: data).locations.filter(\.isValid)
    }

    private struct Response: Decodable {
        let locations: [Location]
    }
}
