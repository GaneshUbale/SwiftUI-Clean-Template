//
//  StubAPIClient.swift
//  SwiftUICleanTemplateTests
//

@testable import SwiftUICleanTemplate

@MainActor
final class StubAPIClient: APIClientProtocol {
    var result: Any
    var error: Error?
    private(set) var requestedEndpoints: [String] = []
    private(set) var requestCallCount = 0

    init(result: Any = [ItemDTO]()) {
        self.result = result
    }

    func request<T: Decodable>(endpoint: String) async throws -> T {
        requestCallCount += 1
        requestedEndpoints.append(endpoint)

        if let error {
            throw error
        }

        guard let typedResult = result as? T else {
            throw StubAPIClientError.unexpectedResponseType
        }

        return typedResult
    }
}

enum StubAPIClientError: Error {
    case unexpectedResponseType
}
