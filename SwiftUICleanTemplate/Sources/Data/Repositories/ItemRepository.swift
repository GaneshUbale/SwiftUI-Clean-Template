//
//  ItemRepository.swift
//  
//
//  Created by Ganesh Ubale on 02/12/26.
//


@MainActor
final class ItemRepository: ItemRepositoryProtocol {
    private let localDataSource: ItemLocalDataSource
    private let remoteDataSource: ItemRemoteDataSource

    init(
        localDataSource: ItemLocalDataSource,
        remoteDataSource: ItemRemoteDataSource
    ) {
        self.localDataSource = localDataSource
        self.remoteDataSource = remoteDataSource
    }

    func fetchItems() async throws -> [Item] {
        try localDataSource.fetchItems()
    }

    func refreshItems() async throws -> [Item] {
        let remoteItems = try await remoteDataSource.fetchItems()
        try localDataSource.upsertRemoteItems(remoteItems)
        return try localDataSource.fetchItems()
    }

    func updateItem(_ item: Item) throws {
        try localDataSource.updateItem(item)
    }
}
