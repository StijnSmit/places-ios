//
//  HTTPClientTests.swift
//  PlacesTests
//
//  Created by Stijn Smit on 08/12/2026.
//

import Foundation
import Testing
@testable import Places

struct HTTPClientTests {
    private struct Greeting: Decodable, Equatable {
        let message: String
    }

    private let url = URL(string: "https://http-client.test/greeting")!

    @Test func decodesBodyThatMatchesTheType() async throws {
        let client = StubHTTPClient(json: #"{"message":"hello"}"#)

        let greeting = try await client.get(Greeting.self, from: url)

        #expect(greeting == Greeting(message: "hello"))
    }

    @Test func throwsOnBodyThatDoesNotMatchTheType() async {
        let client = StubHTTPClient(json: "[]")

        await #expect(throws: DecodingError.self) {
            try await client.get(Greeting.self, from: url)
        }
    }

    @Test func passesOnTheClientsError() async {
        let client = StubHTTPClient(.failure(HTTPError.unexpectedStatus(500)))

        await #expect(throws: HTTPError.unexpectedStatus(500)) {
            try await client.get(Greeting.self, from: url)
        }
    }
}
