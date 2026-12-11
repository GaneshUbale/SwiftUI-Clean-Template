import Foundation

struct NetworkConfiguration {
    let environment: AppEnvironment
    let baseURL: URL
}

enum NetworkConfigurationError: LocalizedError, Equatable {
    case missingEnvironment
    case unsupportedEnvironment(String)
    case missingBaseURL
    case invalidBaseURL(String)

    var errorDescription: String? {
        switch self {
        case .missingEnvironment:
            return "The APP_ENVIRONMENT build setting is missing."
        case .unsupportedEnvironment(let value):
            return "Unsupported app environment: \(value)."
        case .missingBaseURL:
            return "The API_BASE_URL build setting is missing."
        case .invalidBaseURL(let value):
            return "Invalid API base URL: \(value)."
        }
    }
}
