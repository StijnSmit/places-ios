//
//  LocationRow.swift
//  Places
//
//  Created by Stijn Smit on 08/12/2026.
//

import SwiftUI

/// A tappable location: pin, name, coordinates and an arrow that says it opens elsewhere.
struct LocationRow: View {
    let location: Location
    let onOpen: () -> Void
    @State private var taps = 0

    var body: some View {
        Button {
            taps += 1
            onOpen()
        } label: {
            HStack(spacing: 14) {
                PinBadge(bounces: taps)
                VStack(alignment: .leading, spacing: 2) {
                    Text(name)
                        .font(.headline)
                        .fontDesign(.serif)
                        .italic(isUnnamed)
                        .foregroundStyle(isUnnamed ? Color(.secondaryText) : .primary)
                    Text(verbatim: "\(latitude), \(longitude)")
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(Color(.secondaryText))
                }
                Spacer(minLength: 8)
                Image(systemName: "arrow.up.right")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.tint)
            }
            .padding(.vertical, 4)
            // One VoiceOver element that says what the numbers mean, instead of two bare texts.
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(name), latitude \(latitude), longitude \(longitude)")
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityHint("Opens this location in Wikipedia")
    }

    private var isUnnamed: Bool {
        location.name == nil
    }

    private var name: String {
        location.name ?? String(localized: "Unnamed Location")
    }

    private var latitude: String {
        formatted(location.latitude)
    }

    private var longitude: String {
        formatted(location.longitude)
    }

    private func formatted(_ coordinate: Double) -> String {
        coordinate.formatted(.number.precision(.fractionLength(0...5)))
    }
}
