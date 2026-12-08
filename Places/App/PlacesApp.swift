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
                viewModel: LocationsViewModel(
                    repository: RemoteLocationsRepository(),
                    urlOpener: SystemURLOpener()
                )
            )
        }
    }
}
