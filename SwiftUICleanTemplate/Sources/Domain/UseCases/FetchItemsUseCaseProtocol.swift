//
//  FetchItemsUseCaseProtocol.swift
//  
//
//  Created by Ganesh Ubale on 02/12/26.
//


import Foundation

protocol FetchItemsUseCaseProtocol {
    func execute() async throws -> [Item]
}

struct FetchItemsUseCase: FetchItemsUseCaseProtocol {
    private let repository: ItemRepositoryProtocol

    init(repository: ItemRepositoryProtocol) {
        self.repository = repository
    }

    func execute() async throws -> [Item] {
        try await repository.fetchItems()
    }
}
