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
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(spacing: 0) {
                        CoordinateField(title: "Latitude", range: Location.latitudeRange, text: $latitude)
                            .focused($isLatitudeFocused)
                        Divider()
                        CoordinateField(title: "Longitude", range: Location.longitudeRange, text: $longitude)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color(.paper), in: .rect(cornerRadius: 16))

                    if showsValidationMessage {
                        Label("These are not valid coordinates.", systemImage: "exclamationmark.triangle")
                            .font(.footnote)
                            .foregroundStyle(Color(.errorText))
                            .padding(.horizontal, 4)
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }
                }
                .motion(.easeOut(duration: 0.25), value: showsValidationMessage)
                .padding(16)
            }
            .safeAreaInset(edge: .bottom) {
                ProminentButton(title: "Open in Wikipedia", systemImage: "arrow.up.right") {
                    guard let location else { return }
                    dismiss()
                    onOpen(location)
                }
                .disabled(location == nil)
                .accessibilityHint("Opens this location in Wikipedia")
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Custom Location")
                        .font(.headline)
                        .fontDesign(.serif)
                        .accessibilityAddTraits(.isHeader)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) {
                        dismiss()
                    }
                }
            }
            .onAppear {
                isLatitudeFocused = true
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Color(.base))
    }
}

#Preview {
    Color(.base)
        .sheet(isPresented: .constant(true)) {
            CustomLocationView { _ in }
        }
}
