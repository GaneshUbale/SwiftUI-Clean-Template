//
//  AppDIContainer.swift
//  
//
//  Created by Ganesh Ubale on 03/12/26.
//

import SwiftData


@MainActor
final class AppDIContainer {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    private lazy var apiClient: APIClientProtocol = {
        APIClient(baseURL: "https://jsonplaceholder.typicode.com")
    }()

    private lazy var localDataSource = ItemLocalDataSource(modelContext: modelContext)
    private lazy var remoteDataSource = ItemRemoteDataSource(apiClient: apiClient)

    private lazy var itemListViewModel: ItemListViewModel = {
        let repository = ItemRepository(
            localDataSource: localDataSource,
            remoteDataSource: remoteDataSource
        )
        let useCase = FetchItemsUseCase(repository: repository)
        return ItemListViewModel(fetchItemsUseCase: useCase)
    }()

    func makeItemListViewModel() -> ItemListViewModel {
        itemListViewModel
    }
}
