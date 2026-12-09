//
//  URLSessionHTTPClientTests.swift
//  PlacesTests
//
//  Created by Stijn Smit on 08/12/2026.
//

import Foundation
import Testing
@testable import Places

struct URLSessionHTTPClientTests {
    private let client = URLSessionHTTPClient(session: StubURLProtocol.session)

    @Test func returnsTheBodyOfASuccessfulResponse() async throws {
        let url = URL(string: "https://url-session-client.test/success")!
        StubURLProtocol.stub(url, body: "hello")

        let data = try await client.data(from: url)

        #expect(data == Data("hello".utf8))
    }

    @Test(arguments: [199, 404, 500])
    func throwsOnUnsuccessfulStatus(status: Int) async {
        let url = URL(string: "https://url-session-client.test/status/\(status)")!
        StubURLProtocol.stub(url, status: status, body: "ignored")

        await #expect(throws: HTTPError.unexpectedStatus(status)) {
            try await client.data(from: url)
        }
    }

    @Test func throwsOnAResponseThatIsNotHTTP() async {
        // A data URL is answered locally, with a plain URLResponse.
        let url = URL(string: "data:text/plain,hello")!

        await #expect(throws: HTTPError.notHTTP) {
            try await URLSessionHTTPClient().data(from: url)
        }
    }

    @Test func passesOnTransportErrors() async {
        let unstubbed = URL(string: "https://url-session-client.test/unreachable")!

        await #expect(throws: URLError.self) {
            try await client.data(from: unstubbed)
        }
    }
}
