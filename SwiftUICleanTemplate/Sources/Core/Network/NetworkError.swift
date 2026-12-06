//
//  NetworkError.swift
//  
//
//  Created by Ganesh Ubale on 02/12/26.
//


import Foundation

enum NetworkError: LocalizedError {
    case invalidURL
    case invalidResponse
    case statusCode(Int)
    case decodingFailed(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL."
        case .invalidResponse: return "Invalid server response."
        case .statusCode(let code): return "Server returned status code \(code)."
        case .decodingFailed: return "Failed to parse response data."
        }
    }
}
