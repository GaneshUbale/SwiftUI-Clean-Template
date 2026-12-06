//
//  FetchItemsUseCaseTests.swift
//  SwiftUICleanTemplateTests
//

import Testing
@testable import SwiftUICleanTemplate

@MainActor
struct FetchItemsUseCaseTests {
    @Test func executeReturnsItemsFromRepository() async throws {
        let items = [
            Item(id: 1, title: "First", isCompleted: false),
            Item(id: 2, title: "Second", isCompleted: true)
        ]
        let repository = StubItemRepository(result: .success(items))
        let useCase = FetchItemsUseCase(repository: repository)

        let result = try await useCase.execute()

        #expect(result == items)
        #expect(repository.fetchItemsCallCount == 1)
    }

    @Test func executeReturnsEmptyArrayFromRepository() async throws {
        let repository = StubItemRepository(result: .success([]))
        let useCase = FetchItemsUseCase(repository: repository)

        let result = try await useCase.execute()

        #expect(result.isEmpty)
        #expect(repository.fetchItemsCallCount == 1)
    }

    @Test func executePropagatesRepositoryError() async {
        let repository = StubItemRepository(result: .failure(TestError.failed))
        let useCase = FetchItemsUseCase(repository: repository)

        do {
            _ = try await useCase.execute()
            Issue.record("Expected execute() to throw")
        } catch {
            guard error is TestError else {
                Issue.record("Expected TestError.failed, got \(error)")
                return
            }
        }

        #expect(repository.fetchItemsCallCount == 1)
    }

    @Test func executeDelegatesToRepositoryOnEveryCall() async throws {
        let items = [Item(id: 7, title: "Repeated", isCompleted: false)]
        let repository = StubItemRepository(result: .success(items))
        let useCase = FetchItemsUseCase(repository: repository)

        let firstResult = try await useCase.execute()
        let secondResult = try await useCase.execute()

        #expect(firstResult == items)
        #expect(secondResult == items)
        #expect(repository.fetchItemsCallCount == 2)
    }

    @Test func refreshDelegatesToRepository() async throws {
        let items = [Item(id: 7, title: "Remote", isCompleted: true)]
        let repository = StubItemRepository(refreshResult: .success(items))
        let useCase = FetchItemsUseCase(repository: repository)

        let result = try await useCase.refresh()

        #expect(result == items)
        #expect(repository.refreshItemsCallCount == 1)
    }

    @Test func updateItemDelegatesToRepository() throws {
        let item = Item(id: 7, title: "Updated", isCompleted: true)
        let repository = StubItemRepository()
        let useCase = FetchItemsUseCase(repository: repository)

        try useCase.updateItem(item)

        #expect(repository.updatedItems == [item])
    }
}
