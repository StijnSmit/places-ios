//
//  PinBadge.swift
//  Places
//
//  Created by Stijn Smit on 09/12/2026.
//

import SwiftUI

/// The green map pin on a haloed circle that marks a location; bounces whenever `bounces` changes.
struct PinBadge: View {
    let bounces: Int
    @Environment(\.allowsMotion) private var allowsMotion

    var body: some View {
        Image(systemName: "mappin")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .symbolEffect(.bounce, options: .nonRepeating, value: allowsMotion ? bounces : 0)
            .frame(width: 36, height: 36)
            .background(Color(.pin), in: .circle)
            .background(Color(.pinHalo), in: .circle.inset(by: -3))
    }
}
