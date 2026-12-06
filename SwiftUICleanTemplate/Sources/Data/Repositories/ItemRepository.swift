//
//  ItemRepository.swift
//  
//
//  Created by Ganesh Ubale on 02/12/26.
//


import Foundation

final class ItemRepository: ItemRepositoryProtocol {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func fetchItems() async throws -> [Item] {
        let dtos: [ItemDTO] = try await apiClient.request(endpoint: "/todos")
        return dtos.map { $0.toDomain() }
    }
}
