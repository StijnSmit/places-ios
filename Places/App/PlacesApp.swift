//
//  PlacesApp.swift
//  Places
//
//  Created by Stijn Smit on 08/12/2026.
//

import SwiftUI

/// Composition root: the only place that knows which concrete dependencies the app runs with.
@main
struct PlacesApp: App {
    var body: some Scene {
        WindowGroup {
            LocationsView(
                model: LocationsModel(
                    repository: repository,
                    urlOpener: SystemURLOpener()
                )
            )
        }
    }

    private var repository: any LocationsRepository {
        #if DEBUG
        if let repository = FixtureLocationsRepository(environment: ProcessInfo.processInfo.environment) {
            return repository
        }
        #endif
        return RemoteLocationsRepository()
    }
}
