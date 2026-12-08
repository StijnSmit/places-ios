//
//  UITestLocationsRepository.swift
//  Places
//
//  Created by Stijn Smit on 09/12/2026.
//

import Foundation

#if DEBUG
/// Lets UI tests choose what the locations screen loads; not compiled into release builds.
struct UITestLocationsRepository: LocationsRepository {
    private enum Scenario: String {
        case fixture
        case failure
    }

    private let scenario: Scenario

    init?(environment: [String: String]) {
        guard let value = environment["UI_TEST_LOCATIONS"], let scenario = Scenario(rawValue: value) else {
            return nil
        }
        self.scenario = scenario
    }

    func locations() async throws -> [Location] {
        switch scenario {
        case .fixture:
            [
                Location(name: "Amsterdam", latitude: 52.3547498, longitude: 4.8339215),
                Location(name: "Mumbai", latitude: 19.0823998, longitude: 72.8111468),
                Location(name: nil, latitude: 40.4380638, longitude: -3.7495758)
            ]
        case .failure:
            throw URLError(.notConnectedToInternet)
        }
    }
}
#endif
