//
//  SwiftUICleanTemplateApp.swift
//  SwiftUICleanTemplate
//
//  Created by Ganesh Ubale on 03/12/26.
//

import SwiftUI

@main
struct SwiftUICleanTemplateApp: App {
    private let diContainer = AppDIContainer()
    
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                ItemListView(viewModel: diContainer.makeItemListViewModel())
            }
        }
    }
}
