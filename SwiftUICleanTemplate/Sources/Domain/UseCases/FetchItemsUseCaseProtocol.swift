//
//  FetchItemsUseCaseProtocol.swift
//  
//
//  Created by Ganesh Ubale on 02/12/26.
//


import Foundation

protocol FetchItemsUseCaseProtocol {
    func execute() async throws -> [Item]
    func refresh() async throws -> [Item]
    func updateItem(_ item: Item) throws
}

struct FetchItemsUseCase: FetchItemsUseCaseProtocol {
    private let repository: ItemRepositoryProtocol

    init(repository: ItemRepositoryProtocol) {
        self.repository = repository
    }

    func execute() async throws -> [Item] {
        try await repository.fetchItems()
    }

    func refresh() async throws -> [Item] {
        try await repository.refreshItems()
    }

    func updateItem(_ item: Item) throws {
        try repository.updateItem(item)
    }
}
