import Foundation
import Testing
@testable import SwiftUICleanTemplate

@MainActor
struct NetworkConfigFactoryTests {
    @Test(arguments: [
        ("production", "https://jsonplaceholder.typicode.com", AppEnvironment.production),
        ("staging", "https://staging.invalid", AppEnvironment.staging),
        ("dev", "https://dev.invalid", AppEnvironment.dev)
    ])
    func makeBuildsConfigurationForEachEnvironment(
        environment: String,
        baseURL: String,
        expectedEnvironment: AppEnvironment
    ) throws {
        let configuration = try NetworkConfigFactory.make(from: [
            "APP_ENVIRONMENT": environment,
            "API_BASE_URL": baseURL
        ])

        #expect(configuration.environment == expectedEnvironment)
        #expect(configuration.baseURL.absoluteString == baseURL)
    }

    @Test func makeRejectsAnUnsupportedEnvironment() {
        #expect(throws: NetworkConfigurationError.unsupportedEnvironment("qa")) {
            try NetworkConfigFactory.make(from: [
                "APP_ENVIRONMENT": "qa",
                "API_BASE_URL": "https://api.example.com"
            ])
        }
    }

    @Test func makeRejectsANonHTTPBaseURL() {
        #expect(throws: NetworkConfigurationError.invalidBaseURL("file:///tmp/api")) {
            try NetworkConfigFactory.make(from: [
                "APP_ENVIRONMENT": "dev",
                "API_BASE_URL": "file:///tmp/api"
            ])
        }
    }
}
