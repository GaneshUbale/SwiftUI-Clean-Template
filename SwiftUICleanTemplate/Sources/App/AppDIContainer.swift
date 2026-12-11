//
//  AppDIContainer.swift
//  
//
//  Created by Ganesh Ubale on 03/12/26.
//

import SwiftData
import Foundation


@MainActor
final class AppDIContainer {
    private let modelContext: ModelContext
    private let networkConfiguration: NetworkConfiguration

    init(modelContext: ModelContext, networkConfiguration: NetworkConfiguration) {
        self.modelContext = modelContext
        self.networkConfiguration = networkConfiguration
    }

    private lazy var apiClient: APIClientProtocol = {
        APIClient(baseURL: networkConfiguration.baseURL.absoluteString)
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
