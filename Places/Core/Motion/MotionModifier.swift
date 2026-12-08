//
//  MotionModifier.swift
//  Places
//
//  Created by Stijn Smit on 09/12/2026.
//

import SwiftUI

/// Animates changes of `value`, unless the user prefers reduced motion.
struct MotionModifier<Value: Equatable>: ViewModifier {
    let animation: Animation
    let value: Value
    @Environment(\.allowsMotion) private var allowsMotion

    func body(content: Content) -> some View {
        content.animation(allowsMotion ? animation : nil, value: value)
    }
}

extension View {
    func motion(_ animation: Animation, value: some Equatable) -> some View {
        modifier(MotionModifier(animation: animation, value: value))
    }
}
