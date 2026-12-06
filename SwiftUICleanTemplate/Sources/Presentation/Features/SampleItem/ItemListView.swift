//
//  ItemListView.swift
//  
//
//  Created by Ganesh Ubale on 02/12/26.
//


import SwiftUI

struct ItemListView: View {
    @State private var viewModel: ItemListViewModel

    init(viewModel: ItemListViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(spacing: 0) {
            if viewModel.isRefreshing {
                ProgressView()
                    .progressViewStyle(.linear)
            }

            if viewModel.items.isEmpty && (viewModel.isLoading || viewModel.isRefreshing) {
                ProgressView("Loading...")
                Spacer()
            } else if viewModel.items.isEmpty, let error = viewModel.errorMessage {
                ContentUnavailableView {
                    Label("Couldn't Load Items", systemImage: "exclamationmark.triangle")
                } description: {
                    Text(error)
                } actions: {
                    Button("Try Again") {
                        Task { await viewModel.refreshItems() }
                    }
                }
            } else if viewModel.items.isEmpty {
                ContentUnavailableView("No Items", systemImage: "tray")
            } else {
                List {
                    if let error = viewModel.errorMessage {
                        Label(error, systemImage: "exclamationmark.triangle")
                            .foregroundStyle(.red)
                    }

                    ForEach(viewModel.items) { item in
                        NavigationLink(value: ItemRoute.detail(item.id)) {
                            HStack {
                                Text(item.title)
                                Spacer()
                                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(item.isCompleted ? .green : .secondary)
                            }
                        }
                    }
                }
                .refreshable {
                    await viewModel.refreshItems()
                }
            }
        }
        .navigationTitle("Items")
        .navigationDestination(for: ItemRoute.self) { route in
            destination(for: route)
        }
        .task {
            if !viewModel.hasLoadedItems {
                await viewModel.loadItems()
            }
            await viewModel.refreshItems()
        }
    }

    @ViewBuilder
    private func destination(for route: ItemRoute) -> some View {
        switch route {
        case .detail(let itemID):
            if let item = viewModel.item(withID: itemID) {
                ItemDetailView(
                    item: Binding(
                        get: { viewModel.item(withID: itemID) ?? item },
                        set: { viewModel.updateItem($0, for: itemID) }
                    )
                )
            } else {
                ContentUnavailableView("Item not found", systemImage: "questionmark.folder")
            }
        }
    }
}

#Preview {
    ItemListView(
        viewModel: ItemListViewModel(
            fetchItemsUseCase: PreviewFetchItemsUseCase()
        )
    )
}

private struct PreviewFetchItemsUseCase: FetchItemsUseCaseProtocol {
    func execute() async throws -> [Item] {
        [
            Item(id: 1, title: "Buy groceries", isCompleted: true),
            Item(id: 2, title: "Review pull request", isCompleted: false),
            Item(id: 3, title: "Schedule team meeting", isCompleted: false),
            Item(id: 4, title: "Update project notes", isCompleted: true)
        ]
    }

    func refresh() async throws -> [Item] {
        try await execute()
    }

    func updateItem(_ item: Item) throws {}
}
