//
//  TestError.swift
//  SwiftUICleanTemplateTests
//

import Foundation

enum TestError: LocalizedError {
    case failed

    var errorDescription: String? {
        "The request failed."
    }
}
