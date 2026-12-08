//
//  LocationsRepository.swift
//  Places
//
//  Created by Stijn Smit on 08/12/2026.
//

/// Source of the locations to show. The view model depends on this, not on the network.
protocol LocationsRepository: Sendable {
    func locations() async throws -> [Location]
}
