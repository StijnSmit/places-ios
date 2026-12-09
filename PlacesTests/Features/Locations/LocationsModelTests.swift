//
//  LocationsModelTests.swift
//  PlacesTests
//
//  Created by Stijn Smit on 07/12/2026.
//

import Foundation
import Testing
@testable import Places

@MainActor
struct LocationsModelTests {
    private struct Landmark: WikipediaOpenable {
        let wikipediaDestination = WikipediaDestination.places(latitude: 48.8584, longitude: 2.2945)
    }

    private let repository = StubLocationsRepository(.success([.amsterdam]))
    private let failure = Result<[Location], any Error>.failure(URLError(.notConnectedToInternet))

    private func makeModel(urlOpener: SpyURLOpener = SpyURLOpener()) -> LocationsModel {
        LocationsModel(repository: repository, urlOpener: urlOpener)
    }

    // MARK: Loading

    @Test func showsLoadingUntilTheFirstLoad() {
        #expect(makeModel().state == .loading)
    }

    @Test func loadShowsTheLocations() async {
        let model = makeModel()

        await model.load()

        #expect(model.state == .loaded([.amsterdam]))
    }

    @Test func failedLoadShowsTheFailedStateWithoutAnAlert() async {
        repository.result = failure
        let model = makeModel()

        await model.load()

        #expect(model.state == .failed)
        #expect(model.error == nil)
    }

    @Test func retryAfterAFailedLoadShowsTheLocations() async {
        repository.result = failure
        let model = makeModel()
        await model.load()

        repository.result = .success([.amsterdam])
        await model.load()

        #expect(model.state == .loaded([.amsterdam]))
    }

    // MARK: Refreshing

    @Test func refreshReplacesTheLocations() async {
        let model = makeModel()
        await model.load()

        repository.result = .success([.mumbai])
        await model.refresh()

        #expect(model.state == .loaded([.mumbai]))
    }

    @Test func failedRefreshKeepsTheLocationsAndAlerts() async {
        let model = makeModel()
        await model.load()

        repository.result = failure
        await model.refresh()

        #expect(model.state == .loaded([.amsterdam]))
        #expect(model.error == .refreshFailed)
    }

    @Test func canceledRefreshKeepsTheLocationsWithoutAnAlert() async {
        let model = makeModel()
        await model.load()

        repository.result = .failure(CancellationError())
        let refresh = Task { await model.refresh() }
        refresh.cancel()
        await refresh.value

        #expect(model.state == .loaded([.amsterdam]))
        #expect(model.error == nil)
    }

    // MARK: Opening

    @Test func openHandsTheItemsWikipediaLinkToTheSystem() async {
        let urlOpener = SpyURLOpener()
        let model = makeModel(urlOpener: urlOpener)

        await model.open(Landmark())

        #expect(urlOpener.openedURLs == [Landmark().wikipediaDestination.url])
        #expect(model.error == nil)
    }

    @Test func openAlertsWhenWikipediaIsNotInstalled() async {
        let model = makeModel(urlOpener: SpyURLOpener(canOpen: false))

        await model.open(Location.mumbai)

        #expect(model.error == .wikipediaUnavailable)
    }
}
