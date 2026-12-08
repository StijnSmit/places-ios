//
//  LoadState.swift
//  Places
//
//  Created by Stijn Smit on 08/12/2026.
//

/// The life cycle of content that is loaded asynchronously. Reusable by any screen that loads something.
enum LoadState<Value> {
    case loading
    case loaded(Value)
    case failed
}

extension LoadState: Equatable where Value: Equatable {}
extension LoadState: Sendable where Value: Sendable {}
