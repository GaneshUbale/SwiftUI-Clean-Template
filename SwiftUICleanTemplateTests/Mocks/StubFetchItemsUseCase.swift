//
//  StubFetchItemsUseCase.swift
//  SwiftUICleanTemplateTests
//

@testable import SwiftUICleanTemplate

@MainActor
final class StubFetchItemsUseCase: FetchItemsUseCaseProtocol {
    var result: Result<[Item], Error>
    var pauseExecution = false
    private(set) var executeCallCount = 0
    private var pausedContinuation: CheckedContinuation<[Item], any Error>?

    init(result: Result<[Item], Error> = .success([])) {
        self.result = result
    }

    func execute() async throws -> [Item] {
        executeCallCount += 1
        if pauseExecution {
            pauseExecution = false
            return try await withCheckedThrowingContinuation { continuation in
                pausedContinuation = continuation
            }
        }
        return try result.get()
    }

    func resumePausedExecution() {
        pausedContinuation?.resume(with: result)
        pausedContinuation = nil
    }
}
