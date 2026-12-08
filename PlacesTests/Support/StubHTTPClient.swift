//
//  StubHTTPClient.swift
//  PlacesTests
//
//  Created by Stijn Smit on 08/12/2026.
//

import Foundation
@testable import Places

/// Answers every request with a canned result, without a network.
struct StubHTTPClient: HTTPClient {
    let result: Result<Data, any Error>

    init(_ result: Result<Data, any Error>) {
        self.result = result
    }

    init(json: String) {
        self.init(.success(Data(json.utf8)))
    }

    func data(from url: URL) async throws -> Data {
        try result.get()
    }
}
