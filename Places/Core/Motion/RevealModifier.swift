//
//  RevealModifier.swift
//  Places
//
//  Created by Stijn Smit on 09/12/2026.
//

import SwiftUI

/// Fades a view in and lifts it into place when it first appears, one `index` after the other.
struct RevealModifier: ViewModifier {
    let index: Int
    @State private var isRevealed = false

    /// Rows further down are on screen already or off screen, so the stagger stops growing.
    private var delay: Double {
        Double(min(index, 10)) * 0.04
    }

    func body(content: Content) -> some View {
        content
            .opacity(isRevealed ? 1 : 0)
            .offset(y: isRevealed ? 0 : 12)
            .motion(.easeOut(duration: 0.35).delay(delay), value: isRevealed)
            .onAppear { isRevealed = true }
    }
}

extension View {
    func reveal(index: Int) -> some View {
        modifier(RevealModifier(index: index))
    }
}
