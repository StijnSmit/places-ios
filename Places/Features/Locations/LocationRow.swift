//
//  LocationRow.swift
//  Places
//
//  Created by Stijn Smit on 08/12/2026.
//

import SwiftUI

struct LocationRow: View {
    let location: Location

    var body: some View {
        VStack(alignment: .leading) {
            Text(name)
                .font(.headline)
            Text(verbatim: "\(latitude), \(longitude)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        // One VoiceOver element that says what the numbers mean, instead of two bare texts.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(name), latitude \(latitude), longitude \(longitude)")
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
