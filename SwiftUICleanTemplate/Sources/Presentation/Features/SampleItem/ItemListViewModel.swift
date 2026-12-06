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
    private(set) var isRefreshing = false
    private(set) var hasLoadedItems = false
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

        do {
            try fetchItemsUseCase.updateItem(updatedItem)
            items[index] = updatedItem
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func loadItems() async {
        isLoading = true
        errorMessage = nil
        defer {
            isLoading = false
            hasLoadedItems = true
        }

        do {
            items = try await fetchItemsUseCase.execute()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func refreshItems() async {
        guard !isRefreshing else { return }
        isRefreshing = true
        errorMessage = nil
        defer { isRefreshing = false }

        do {
            items = try await fetchItemsUseCase.refresh()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
