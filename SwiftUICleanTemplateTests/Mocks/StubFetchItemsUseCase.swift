//
//  StubFetchItemsUseCase.swift
//  SwiftUICleanTemplateTests
//

@testable import SwiftUICleanTemplate

@MainActor
final class StubFetchItemsUseCase: FetchItemsUseCaseProtocol {
    var result: Result<[Item], Error>
    var refreshResult: Result<[Item], Error> = .success([])
    var pauseExecution = false
    private(set) var executeCallCount = 0
    private(set) var refreshCallCount = 0
    private(set) var updatedItems: [Item] = []
    var updateError: Error?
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

    func refresh() async throws -> [Item] {
        refreshCallCount += 1
        return try refreshResult.get()
    }

    func updateItem(_ item: Item) throws {
        if let updateError {
            throw updateError
        }
        updatedItems.append(item)
    }

    func resumePausedExecution() {
        pausedContinuation?.resume(with: result)
        pausedContinuation = nil
    }
}
