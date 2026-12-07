//
//  PlacesApp.swift
//  Places
//
//  Created by Stijn Smit on 07/12/2026.
//

import SwiftUI

@main
struct PlacesApp: App {
    var body: some Scene {
        WindowGroup {
            LocationsView(viewModel: LocationsViewModel(fetch: RemoteLocations.fetch))
        }
    }
}
