//
//  LocationsView.swift
//  Places
//
//  Created by Stijn Smit on 07/12/2026.
//

import SwiftUI

struct LocationsView: View {
    @State private var model: LocationsModel
    @State private var isEnteringCustomLocation = false
    /// Counts opened locations; each change plays the selection haptic.
    @State private var openCount = 0

    init(model: LocationsModel) {
        _model = State(initialValue: model)
    }

    var body: some View {
        VStack(spacing: 0) {
            LocationsHeader()
            content
                .motion(.easeInOut(duration: 0.3), value: model.state)
        }
        .background(Color(.base))
        .safeAreaInset(edge: .bottom) {
            ProminentButton(title: "Custom Location", systemImage: "scope") {
                isEnteringCustomLocation = true
            }
            .accessibilityHint("Enter coordinates to open in Wikipedia")
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
        .task {
            await model.load()
        }
        .sheet(isPresented: $isEnteringCustomLocation) {
            CustomLocationView(onOpen: open)
        }
        .alert(isPresented: isShowingError, error: model.error) { _ in
            Button("OK", role: .cancel) {}
        } message: { error in
            Text(error.recoverySuggestion ?? "")
        }
        .sensoryFeedback(.selection, trigger: openCount)
    }

    @ViewBuilder
    private var content: some View {
        switch model.state {
        case .loading:
            ProgressView("Loading locations…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .transition(.opacity)
        case .failed:
            ContentUnavailableView {
                Label("Could Not Load Locations", systemImage: "wifi.exclamationmark")
            } description: {
                Text("Check your connection and try again.")
            } actions: {
                Button("Try Again") {
                    Task { await model.load() }
                }
                .buttonStyle(.borderedProminent)
            }
            .transition(.opacity)
        case .loaded(let locations) where locations.isEmpty:
            ContentUnavailableView("No Locations", systemImage: "mappin.slash")
                .transition(.opacity)
        case .loaded(let locations):
            // shortcut: rows are identified by value because the feed has no ids; switch to ids if it gets them.
            List(Array(locations.enumerated()), id: \.element) { index, location in
                LocationRow(location: location) {
                    open(location)
                }
                .reveal(index: index)
                .listRowBackground(Color(.paper))
            }
            .scrollContentBackground(.hidden)
            .refreshable {
                await model.refresh()
            }
            .transition(.opacity)
        }
    }

    /// The alert is shown for as long as the model has an error; dismissing it clears the error.
    private var isShowingError: Binding<Bool> {
        Binding {
            model.error != nil
        } set: { isShowing in
            if !isShowing { model.error = nil }
        }
    }

    private func open(_ location: Location) {
        openCount += 1
        Task { await model.open(location) }
    }
}

#if DEBUG
#Preview("Loaded") {
    LocationsView(model: .preview(.fixture))
}

#Preview("Failed") {
    LocationsView(model: .preview(.failure))
}

private extension LocationsModel {
    static func preview(_ scenario: FixtureLocationsRepository.Scenario) -> LocationsModel {
        LocationsModel(repository: FixtureLocationsRepository(scenario), urlOpener: SystemURLOpener())
    }
}
#endif
