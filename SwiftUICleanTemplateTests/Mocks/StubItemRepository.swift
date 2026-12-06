//
//  StubItemRepository.swift
//  SwiftUICleanTemplateTests
//

@testable import SwiftUICleanTemplate

@MainActor
final class StubItemRepository: ItemRepositoryProtocol {
    var result: Result<[Item], Error>
    private(set) var fetchItemsCallCount = 0

    init(result: Result<[Item], Error> = .success([])) {
        self.result = result
    }

    func fetchItems() async throws -> [Item] {
        fetchItemsCallCount += 1
        return try result.get()
    }
}
