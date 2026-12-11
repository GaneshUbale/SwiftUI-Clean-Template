import Foundation

enum NetworkConfigFactory {
    static func make(from infoDictionary: [String: Any]) throws -> NetworkConfiguration {
        guard let environmentValue = infoDictionary[NetworkConstants.appEnvironmentInfoKey] as? String else {
            throw NetworkConfigurationError.missingEnvironment
        }
        guard let environment = AppEnvironment(rawValue: environmentValue) else {
            throw NetworkConfigurationError.unsupportedEnvironment(environmentValue)
        }
        guard let baseURLValue = infoDictionary[NetworkConstants.apiBaseURLInfoKey] as? String else {
            throw NetworkConfigurationError.missingBaseURL
        }
        guard
            let baseURL = URL(string: baseURLValue),
            let scheme = baseURL.scheme?.lowercased(),
            ["http", "https"].contains(scheme),
            baseURL.host != nil
        else {
            throw NetworkConfigurationError.invalidBaseURL(baseURLValue)
        }

        return NetworkConfiguration(environment: environment, baseURL: baseURL)
    }
}
