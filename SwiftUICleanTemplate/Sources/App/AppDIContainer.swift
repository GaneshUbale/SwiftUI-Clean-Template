//
//  AppDIContainer.swift
//  
//
//  Created by Ganesh Ubale on 03/12/26.
//


@MainActor
final class AppDIContainer {
    private lazy var apiClient: APIClientProtocol = {
        APIClient(baseURL: "https://jsonplaceholder.typicode.com")
    }()

    private lazy var itemListViewModel: ItemListViewModel = {
        let repository = ItemRepository(apiClient: apiClient)
        let useCase = FetchItemsUseCase(repository: repository)
        return ItemListViewModel(fetchItemsUseCase: useCase)
    }()

    func makeItemListViewModel() -> ItemListViewModel {
        itemListViewModel
    }
}
