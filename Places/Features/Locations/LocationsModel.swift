//
//  LocationsModel.swift
//  Places
//
//  Created by Stijn Smit on 08/12/2026.
//

import Observation

/// The state and actions of the locations screen. Owned by the view with @State, as Apple's Observation guidance describes.
@MainActor
@Observable
final class LocationsModel {
    private(set) var state = LoadState<[Location]>.loading
    /// The problem to show in an alert, if any.
    var error: LocationsError?

    private let repository: any LocationsRepository
    private let urlOpener: any URLOpener

    init(repository: any LocationsRepository, urlOpener: any URLOpener) {
        self.repository = repository
        self.urlOpener = urlOpener
    }

    /// Initial load and retry: replaces whatever is on screen.
    func load() async {
        state = .loading
        await fetch { state = .failed }
    }

    /// Pull to refresh: a failure keeps the locations already on screen.
    func refresh() async {
        await fetch { error = .refreshFailed }
    }

    func open(_ item: some WikipediaOpenable) async {
        if await !urlOpener.open(item.wikipediaDestination.url) {
            error = .wikipediaUnavailable
        }
    }

    private func fetch(onFailure: () -> Void) async {
        do {
            state = .loaded(try await repository.locations())
        } catch {
            // A canceled fetch (view went away, refresh interrupted) is not a failure worth showing.
            guard !Task.isCancelled else { return }
            onFailure()
        }
    }
}
