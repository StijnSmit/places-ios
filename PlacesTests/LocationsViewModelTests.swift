//
//  LocationsViewModelTests.swift
//  PlacesTests
//
//  Created by Stijn Smit on 07/12/2026.
//

import Foundation
import Testing
@testable import Places

@MainActor
struct LocationsViewModelTests {
    private let amsterdam = Location(name: "Amsterdam", latitude: 52.3547498, longitude: 4.8339215)

    @Test func startsLoading() {
        let viewModel = LocationsViewModel { [] }
        #expect(viewModel.state == .loading)
    }

    @Test func loadShowsFetchedLocations() async {
        let viewModel = LocationsViewModel { [amsterdam] }
        await viewModel.load()
        #expect(viewModel.state == .loaded([amsterdam]))
    }

    @Test func loadFailureShowsFailedState() async {
        let viewModel = LocationsViewModel { throw URLError(.notConnectedToInternet) }
        await viewModel.load()
        #expect(viewModel.state == .failed)
    }
}
