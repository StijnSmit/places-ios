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

    private let client = HTTPClient(session: StubURLProtocol.session)

    @Test func decodesSuccessfulResponse() async throws {
        let url = URL(string: "https://http-client.test/success")!
        StubURLProtocol.stub(url, body: #"{"message":"hello"}"#)

        let greeting = try await client.get(Greeting.self, from: url)

        #expect(greeting == Greeting(message: "hello"))
    }

    @Test(arguments: [199, 404, 500])
    func throwsOnUnsuccessfulStatus(status: Int) async {
        let url = URL(string: "https://http-client.test/status/\(status)")!
        StubURLProtocol.stub(url, status: status, body: #"{"message":"ignored"}"#)

        await #expect(throws: HTTPError.unexpectedStatus(status)) {
            try await client.get(Greeting.self, from: url)
        }
    }

    @Test func throwsOnBodyThatDoesNotMatchTheType() async {
        let url = URL(string: "https://http-client.test/malformed")!
        StubURLProtocol.stub(url, body: "[]")

        await #expect(throws: DecodingError.self) {
            try await client.get(Greeting.self, from: url)
        }
    }

    @Test func passesOnTransportErrors() async {
        let unstubbed = URL(string: "https://http-client.test/unreachable")!

        await #expect(throws: URLError.self) {
            try await client.get(Greeting.self, from: unstubbed)
        }
    }
}
