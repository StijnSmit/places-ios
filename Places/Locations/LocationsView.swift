//
//  LocationsView.swift
//  Places
//
//  Created by Stijn Smit on 07/12/2026.
//

import SwiftUI

struct LocationsView: View {
    @State private var viewModel: LocationsViewModel
    @State private var isEnteringCustomLocation = false
    @State private var isShowingOpenFailure = false
    @Environment(\.openURL) private var openURL

    init(viewModel: LocationsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Places")
                .toolbar {
                    Button("Custom Location", systemImage: "mappin.and.ellipse") {
                        isEnteringCustomLocation = true
                    }
                    .accessibilityHint("Enter coordinates to open in Wikipedia")
                }
        }
        .task {
            await viewModel.load()
        }
        .sheet(isPresented: $isEnteringCustomLocation) {
            CustomLocationView(onOpen: open)
        }
        .alert("Wikipedia Could Not Be Opened", isPresented: $isShowingOpenFailure) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Install the modified Wikipedia app and try again.")
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView("Loading locations…")
        case .failed:
            ContentUnavailableView {
                Label("Could Not Load Locations", systemImage: "wifi.exclamationmark")
            } description: {
                Text("Check your connection and try again.")
            } actions: {
                Button("Try Again") {
                    Task { await viewModel.retry() }
                }
            }
        case .loaded(let locations) where locations.isEmpty:
            ContentUnavailableView("No Locations", systemImage: "mappin.slash")
        case .loaded(let locations):
            List(locations, id: \.self) { location in
                Button {
                    open(location)
                } label: {
                    LocationRow(location: location)
                }
                .tint(.primary) // rows read as content, not as blue links
                .accessibilityHint("Opens this location in Wikipedia")
            }
            .refreshable {
                await viewModel.load()
            }
        }
    }

    private func open(_ location: Location) {
        openURL(WikipediaDeepLink.places(at: location)) { accepted in
            isShowingOpenFailure = !accepted
        }
    }
}
