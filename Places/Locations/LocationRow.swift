//
//  LocationRow.swift
//  Places
//
//  Created by Stijn Smit on 07/12/2026.
//

import SwiftUI

struct LocationRow: View {
    let location: Location

    var body: some View {
        VStack(alignment: .leading) {
            Text(location.name ?? String(localized: "Unnamed Location"))
                .font(.headline)
            Text("\(formatted(location.latitude)), \(formatted(location.longitude))")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(location.name ?? String(localized: "Unnamed Location")), latitude \(formatted(location.latitude)), longitude \(formatted(location.longitude))")
    }

    private func formatted(_ coordinate: Double) -> String {
        coordinate.formatted(.number.precision(.fractionLength(0...5)))
    }
}
