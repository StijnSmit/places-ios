//
//  EnvironmentValues+Motion.swift
//  Places
//
//  Created by Stijn Smit on 09/12/2026.
//

import SwiftUI

extension EnvironmentValues {
    /// False when the user prefers reduced motion. Every animation in the app asks this one value.
    var allowsMotion: Bool {
        !accessibilityReduceMotion
    }
}
