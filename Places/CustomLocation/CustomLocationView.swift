//
//  CustomLocationView.swift
//  Places
//
//  Created by Stijn Smit on 07/12/2026.
//

import SwiftUI

struct CustomLocationView: View {
    let onOpen: (Location) -> Void

    @State private var latitude = ""
    @State private var longitude = ""
    @FocusState private var isLatitudeFocused: Bool
    @Environment(\.dismiss) private var dismiss

    private var location: Location? {
        Location(latitudeText: latitude, longitudeText: longitude)
    }

    private var showsValidationMessage: Bool {
        location == nil && !latitude.isEmpty && !longitude.isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    // decimalPad has no minus sign, which western and southern coordinates need.
                    TextField("Latitude", text: $latitude, prompt: Text("Latitude, -90 to 90"))
                        .accessibilityLabel("Latitude") // with a prompt, the title alone is not exposed
                        .focused($isLatitudeFocused)
                    TextField("Longitude", text: $longitude, prompt: Text("Longitude, -180 to 180"))
                        .accessibilityLabel("Longitude")
                } footer: {
                    if showsValidationMessage {
                        Text("Enter a latitude between -90 and 90 and a longitude between -180 and 180.")
                            .foregroundStyle(.red)
                    }
                }
                .keyboardType(.numbersAndPunctuation)
                .autocorrectionDisabled()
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
