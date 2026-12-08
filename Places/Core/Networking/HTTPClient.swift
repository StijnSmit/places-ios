//
//  HTTPClient.swift
//  Places
//
//  Created by Stijn Smit on 08/12/2026.
//

import Foundation

/// Fetches JSON over HTTP and decodes it. Works for any endpoint and any `Decodable` type.
struct HTTPClient: Sendable {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func get<Response: Decodable>(_ type: Response.Type = Response.self, from url: URL) async throws -> Response {
        let (data, response) = try await session.data(from: url)
        guard let status = (response as? HTTPURLResponse)?.statusCode else {
            throw HTTPError.notHTTP
        }
        guard (200..<300).contains(status) else {
            throw HTTPError.unexpectedStatus(status)
        }
        return try JSONDecoder().decode(Response.self, from: data)
    }
}
