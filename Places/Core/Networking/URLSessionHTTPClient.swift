//
//  URLSessionHTTPClient.swift
//  Places
//
//  Created by Stijn Smit on 08/12/2026.
//

import Foundation

/// The production `HTTPClient`, backed by a `URLSession`.
struct URLSessionHTTPClient: HTTPClient {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func data(from url: URL) async throws -> Data {
        // The local cache would answer a pull to refresh with the old body for as long as the server allows.
        let request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData)
        let (data, response) = try await session.data(for: request)
        guard let status = (response as? HTTPURLResponse)?.statusCode else {
            throw HTTPError.notHTTP
        }
        guard (200..<300).contains(status) else {
            throw HTTPError.unexpectedStatus(status)
        }
        return data
    }
}
