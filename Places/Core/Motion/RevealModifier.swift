//
//  RevealModifier.swift
//  Places
//
//  Created by Stijn Smit on 09/12/2026.
//

import SwiftUI

/// Fades a view in and lifts it into place when `isRevealed` turns true, one `index` after the other.
/// A view created after that, such as a row scrolled into view, is simply there.
struct RevealModifier: ViewModifier {
    let index: Int
    let isRevealed: Bool

    /// Rows past the first screen are not visible during the reveal, so the stagger stops growing.
    private var delay: Double {
        Double(min(index, 10)) * 0.04
    }

    func body(content: Content) -> some View {
        content
            .opacity(isRevealed ? 1 : 0)
            .offset(y: isRevealed ? 0 : 12)
            .motion(.easeOut(duration: 0.35).delay(delay), value: isRevealed)
    }
}

extension View {
    func reveal(index: Int, when isRevealed: Bool) -> some View {
        modifier(RevealModifier(index: index, isRevealed: isRevealed))
    }
}
