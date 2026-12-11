//
//  SwiftUICleanTemplateApp.swift
//  SwiftUICleanTemplate
//
//  Created by Ganesh Ubale on 03/12/26.
//

import SwiftUI
import SwiftData

@main
struct SwiftUICleanTemplateApp: App {
    private let modelContainer: ModelContainer
    private let diContainer: AppDIContainer

    init() {
        do {
            let networkConfiguration = try NetworkConfigFactory.make(from: Bundle.main.infoDictionary ?? [:])
            let modelContainer = try ModelContainer(for: ItemRecord.self)
            self.modelContainer = modelContainer
            self.diContainer = AppDIContainer(
                modelContext: modelContainer.mainContext,
                networkConfiguration: networkConfiguration
            )
        } catch {
            fatalError("Failed to initialize the app: \(error.localizedDescription)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                ItemListView(viewModel: diContainer.makeItemListViewModel())
            }
        }
        .modelContainer(modelContainer)
    }
}
