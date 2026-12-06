//
//  ItemRepositoryProtocol.swift
//  
//
//  Created by Ganesh Ubale on 02/12/26.
//


@MainActor
protocol ItemRepositoryProtocol {
    func fetchItems() async throws -> [Item]
    func refreshItems() async throws -> [Item]
    func updateItem(_ item: Item) throws
}
