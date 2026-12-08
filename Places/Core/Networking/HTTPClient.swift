//
//  HTTPClient.swift
//  Places
//
//  Created by Stijn Smit on 08/12/2026.
//

import Foundation

/// Downloads data over HTTP. Features depend on this protocol, so tests can answer without a network.
protocol HTTPClient: Sendable {
    /// The body of a successful (2xx) response. Throws `HTTPError` for anything else.
    func data(from url: URL) async throws -> Data
}

extension HTTPClient {
    /// Downloads JSON and decodes it into any `Decodable` type.
    func get<Response: Decodable>(_ type: Response.Type = Response.self, from url: URL) async throws -> Response {
        try JSONDecoder().decode(Response.self, from: await data(from: url))
    }
}
