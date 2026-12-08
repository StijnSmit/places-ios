//
//  WikipediaOpenable.swift
//  Places
//
//  Created by Stijn Smit on 08/12/2026.
//

/// Something the user can open in Wikipedia. Conform a model to make it openable from any screen.
protocol WikipediaOpenable {
    var wikipediaDestination: WikipediaDestination { get }
}
