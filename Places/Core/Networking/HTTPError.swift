//
//  HTTPError.swift
//  Places
//
//  Created by Stijn Smit on 08/12/2026.
//

enum HTTPError: Error, Equatable {
    case notHTTP
    case unexpectedStatus(Int)
}
