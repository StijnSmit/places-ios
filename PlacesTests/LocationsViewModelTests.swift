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
    private let repository = StubLocationsRepository(.success([.amsterdam]))
    private let failure = Result<[Location], any Error>.failure(URLError(.notConnectedToInternet))

    private func makeViewModel(urlOpener: SpyURLOpener = SpyURLOpener()) -> LocationsViewModel {
        LocationsViewModel(repository: repository, urlOpener: urlOpener)
    }

    // MARK: Loading

    @Test func showsLoadingUntilTheFirstLoad() {
        #expect(makeViewModel().state == .loading)
    }

    @Test func loadShowsTheLocations() async {
        let viewModel = makeViewModel()

        await viewModel.load()

        #expect(viewModel.state == .loaded([.amsterdam]))
    }

    @Test func failedLoadShowsTheFailedStateWithoutAnAlert() async {
        repository.result = failure
        let viewModel = makeViewModel()

        await viewModel.load()

        #expect(viewModel.state == .failed)
        #expect(viewModel.error == nil)
    }

    @Test func retryAfterAFailedLoadShowsTheLocations() async {
        repository.result = failure
        let viewModel = makeViewModel()
        await viewModel.load()

        repository.result = .success([.amsterdam])
        await viewModel.load()

        #expect(viewModel.state == .loaded([.amsterdam]))
    }

    // MARK: Refreshing

    @Test func refreshReplacesTheLocations() async {
        let viewModel = makeViewModel()
        await viewModel.load()

        repository.result = .success([.mumbai])
        await viewModel.refresh()

        #expect(viewModel.state == .loaded([.mumbai]))
    }

    @Test func failedRefreshKeepsTheLocationsAndAlerts() async {
        let viewModel = makeViewModel()
        await viewModel.load()

        repository.result = failure
        await viewModel.refresh()

        #expect(viewModel.state == .loaded([.amsterdam]))
        #expect(viewModel.error == .refreshFailed)
    }

    // MARK: Opening

    @Test func openHandsTheWikipediaLinkForTheLocationToTheSystem() async {
        let urlOpener = SpyURLOpener()
        let viewModel = makeViewModel(urlOpener: urlOpener)

        await viewModel.open(.mumbai)

        #expect(urlOpener.openedURLs == [WikipediaDeepLink.places(at: .mumbai)])
        #expect(viewModel.error == nil)
    }

    @Test func openAlertsWhenWikipediaIsNotInstalled() async {
        let viewModel = makeViewModel(urlOpener: SpyURLOpener(canOpen: false))

        await viewModel.open(.mumbai)

        #expect(viewModel.error == .wikipediaUnavailable)
    }
}
