//
//  StubLocationsRepository.swift
//  PlacesTests
//
//  Created by Stijn Smit on 08/12/2026.
//

@testable import Places

@MainActor
final class StubLocationsRepository: LocationsRepository {
    var result: Result<[Location], any Error>

    init(_ result: Result<[Location], any Error>) {
        self.result = result
    }

    func locations() async throws -> [Location] {
        try result.get()
    }
}
