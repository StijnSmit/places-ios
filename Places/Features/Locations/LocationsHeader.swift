//
//  LocationsHeader.swift
//  Places
//
//  Created by Stijn Smit on 09/12/2026.
//

import SwiftUI

/// The screen title and its one-line purpose; replaces a navigation bar title so it shows in every state.
struct LocationsHeader: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Places")
                .font(.largeTitle.bold())
                .fontDesign(.serif)
                .accessibilityAddTraits(.isHeader)
            Text("Pick a location to explore it in Wikipedia.")
                .font(.callout)
                .foregroundStyle(Color(.secondaryText))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 12)
    }
}
