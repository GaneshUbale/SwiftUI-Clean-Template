//
//  ItemRepositoryTests.swift
//  SwiftUICleanTemplateTests
//

import Testing
@testable import SwiftUICleanTemplate

@MainActor
struct ItemRepositoryTests {
    @Test func fetchItemsRequestsTodosAndMapsDTOsToDomainItems() async throws {
        let apiClient = StubAPIClient(result: [
            ItemDTO(id: 1, title: "First", completed: false),
            ItemDTO(id: 2, title: "Second", completed: true)
        ])
        let repository = ItemRepository(apiClient: apiClient)

        let items = try await repository.fetchItems()

        #expect(apiClient.requestedEndpoints == ["/todos"])
        #expect(items == [
            Item(id: 1, title: "First", isCompleted: false),
            Item(id: 2, title: "Second", isCompleted: true)
        ])
    }

    @Test func fetchItemsReturnsEmptyArrayWhenAPIReturnsNoItems() async throws {
        let apiClient = StubAPIClient(result: [ItemDTO]())
        let repository = ItemRepository(apiClient: apiClient)

        let items = try await repository.fetchItems()

        #expect(items.isEmpty)
        #expect(apiClient.requestedEndpoints == ["/todos"])
        #expect(apiClient.requestCallCount == 1)
    }

    @Test func fetchItemsPropagatesAPIError() async {
        let apiClient = StubAPIClient()
        apiClient.error = TestError.failed
        let repository = ItemRepository(apiClient: apiClient)

        do {
            _ = try await repository.fetchItems()
            Issue.record("Expected fetchItems() to throw")
        } catch {
            guard error is TestError else {
                Issue.record("Expected TestError.failed, got \(error)")
                return
            }
        }

        #expect(apiClient.requestedEndpoints == ["/todos"])
        #expect(apiClient.requestCallCount == 1)
    }

    @Test func fetchItemsMapsEveryDTOFieldToDomainItem() async throws {
        let apiClient = StubAPIClient(result: [
            ItemDTO(id: 42, title: "Mapped title", completed: true)
        ])
        let repository = ItemRepository(apiClient: apiClient)

        let items = try await repository.fetchItems()

        #expect(items.count == 1)
        #expect(items[0].id == 42)
        #expect(items[0].title == "Mapped title")
        #expect(items[0].isCompleted == true)
    }

    @Test func fetchItemsRequestsTodosOnEveryCallWithoutCaching() async throws {
        let apiClient = StubAPIClient(result: [ItemDTO]())
        let repository = ItemRepository(apiClient: apiClient)

        _ = try await repository.fetchItems()
        _ = try await repository.fetchItems()

        #expect(apiClient.requestedEndpoints == ["/todos", "/todos"])
        #expect(apiClient.requestCallCount == 2)
    }
}
