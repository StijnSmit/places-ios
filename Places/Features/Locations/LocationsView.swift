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
        .alert(isPresented: isShowingError, error: viewModel.error) { _ in
            Button("OK", role: .cancel) {}
        } message: { error in
            Text(error.recoverySuggestion ?? "")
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
                    Task { await viewModel.load() }
                }
            }
        case .loaded(let locations) where locations.isEmpty:
            ContentUnavailableView("No Locations", systemImage: "mappin.slash")
        case .loaded(let locations):
            // shortcut: rows are identified by value because the feed has no ids; switch to ids if it gets them.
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
                await viewModel.refresh()
            }
        }
    }

    /// The alert is shown for as long as the view model has an error; dismissing it clears the error.
    private var isShowingError: Binding<Bool> {
        Binding {
            viewModel.error != nil
        } set: { isShowing in
            if !isShowing { viewModel.error = nil }
        }
    }

    private func open(_ location: Location) {
        Task { await viewModel.open(location) }
    }
}
