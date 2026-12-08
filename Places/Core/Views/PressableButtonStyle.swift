//
//  PressableButtonStyle.swift
//  Places
//
//  Created by Stijn Smit on 09/12/2026.
//

import SwiftUI

/// Shrinks the label slightly while pressed, so a tap feels physical.
struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .contentShape(.rect)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .motion(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
