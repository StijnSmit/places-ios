//
//  LocationsViewModel.swift
//  Places
//
//  Created by Stijn Smit on 07/12/2026.
//

import Observation

@MainActor
@Observable
final class LocationsViewModel {
    enum State: Equatable {
        case loading
        case loaded([Location])
        case failed
    }

    private(set) var state = State.loading
    private let fetch: @Sendable () async throws -> [Location]

    init(fetch: @escaping @Sendable () async throws -> [Location]) {
        self.fetch = fetch
    }

    func load() async {
        do {
            state = .loaded(try await fetch())
        } catch {
            // A cancelled load (view went away, refresh interrupted) is not a failure worth showing.
            guard !Task.isCancelled else { return }
            state = .failed
        }
    }

    func retry() async {
        state = .loading
        await load()
    }
}
