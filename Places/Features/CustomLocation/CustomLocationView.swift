//
//  CustomLocationView.swift
//  Places
//
//  Created by Stijn Smit on 07/12/2026.
//

import SwiftUI

/// A form for coordinates the user types in. Reports the resulting location through `onOpen`.
struct CustomLocationView: View {
    let onOpen: (Location) -> Void

    @State private var latitude = ""
    @State private var longitude = ""
    @FocusState private var isLatitudeFocused: Bool
    @Environment(\.dismiss) private var dismiss

    private var location: Location? {
        Location(latitudeText: latitude, longitudeText: longitude)
    }

    /// Only complain once both fields have input, not while the user is still typing the first.
    private var showsValidationMessage: Bool {
        location == nil && !latitude.isEmpty && !longitude.isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    CoordinateField(title: "Latitude", range: Location.latitudeRange, text: $latitude)
                        .focused($isLatitudeFocused)
                    CoordinateField(title: "Longitude", range: Location.longitudeRange, text: $longitude)
                } footer: {
                    if showsValidationMessage {
                        Label("These are not valid coordinates.", systemImage: "exclamationmark.triangle")
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Custom Location")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Open") {
                        guard let location else { return }
                        dismiss()
                        onOpen(location)
                    }
                    .disabled(location == nil)
                    .accessibilityHint("Opens this location in Wikipedia")
                }
            }
            .onAppear {
                isLatitudeFocused = true
            }
        }
    }
}
