//
//  ItemListViewModel.swift
//  
//
//  Created by Ganesh Ubale on 02/12/26.
//


import Foundation
import Observation

@MainActor
@Observable
final class ItemListViewModel {
    private(set) var items: [Item] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private let fetchItemsUseCase: FetchItemsUseCaseProtocol

    init(fetchItemsUseCase: FetchItemsUseCaseProtocol) {
        self.fetchItemsUseCase = fetchItemsUseCase
    }

    func item(withID id: Item.ID) -> Item? {
        items.first { $0.id == id }
    }

    func updateItem(_ updatedItem: Item, for id: Item.ID) {
        guard updatedItem.id == id,
              let index = items.firstIndex(where: { $0.id == id }) else { return }

        items[index] = updatedItem
    }

    func loadItems() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            items = try await fetchItemsUseCase.execute()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
