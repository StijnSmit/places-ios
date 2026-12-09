//
//  FixtureLocationsRepository.swift
//  Places
//
//  Created by Stijn Smit on 09/12/2026.
//

import Foundation

#if DEBUG
/// Fixed answers for UI tests and previews, so neither depends on the network; not compiled into release builds.
struct FixtureLocationsRepository: LocationsRepository {
    enum Scenario: String {
        case fixture
        case empty
        case failure
    }

    private let scenario: Scenario

    init(_ scenario: Scenario) {
        self.scenario = scenario
    }

    /// The scenario a UI test asked for through `UI_TEST_LOCATIONS`, if any.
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
        case .empty:
            []
        case .failure:
            throw URLError(.notConnectedToInternet)
        }
    }
}
#endif
