//
//  StubItemRepository.swift
//  SwiftUICleanTemplateTests
//

@testable import SwiftUICleanTemplate

@MainActor
final class StubItemRepository: ItemRepositoryProtocol {
    var result: Result<[Item], Error>
    var refreshResult: Result<[Item], Error>
    private(set) var fetchItemsCallCount = 0
    private(set) var refreshItemsCallCount = 0
    private(set) var updatedItems: [Item] = []
    var updateError: Error?

    init(
        result: Result<[Item], Error> = .success([]),
        refreshResult: Result<[Item], Error> = .success([])
    ) {
        self.result = result
        self.refreshResult = refreshResult
    }

    func fetchItems() async throws -> [Item] {
        fetchItemsCallCount += 1
        return try result.get()
    }

    func refreshItems() async throws -> [Item] {
        refreshItemsCallCount += 1
        return try refreshResult.get()
    }

    func updateItem(_ item: Item) throws {
        if let updateError {
            throw updateError
        }
        updatedItems.append(item)
    }
}
