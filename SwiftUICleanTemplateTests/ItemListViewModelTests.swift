//
//  ItemListViewModelTests.swift
//  SwiftUICleanTemplateTests
//

import Testing
@testable import SwiftUICleanTemplate

@MainActor
struct ItemListViewModelTests {
    @Test func initialStateIsEmptyAndReady() {
        let viewModel = ItemListViewModel(fetchItemsUseCase: StubFetchItemsUseCase())

        #expect(viewModel.items.isEmpty)
        #expect(viewModel.isLoading == false)
        #expect(viewModel.errorMessage == nil)
    }

    @Test func itemWithMatchingIDReturnsItem() async {
        let firstItem = Item(id: 1, title: "First", isCompleted: false)
        let secondItem = Item(id: 2, title: "Second", isCompleted: true)
        let viewModel = ItemListViewModel(
            fetchItemsUseCase: StubFetchItemsUseCase(result: .success([firstItem, secondItem]))
        )
        await viewModel.loadItems()

        #expect(viewModel.item(withID: 2) == secondItem)
    }

    @Test func itemWithUnknownIDReturnsNil() async {
        let viewModel = ItemListViewModel(
            fetchItemsUseCase: StubFetchItemsUseCase(
                result: .success([Item(id: 1, title: "First", isCompleted: false)])
            )
        )
        await viewModel.loadItems()

        #expect(viewModel.item(withID: 999) == nil)
    }

    @Test func updateItemReplacesMatchingItem() async {
        let original = Item(id: 1, title: "Original", isCompleted: false)
        let updated = Item(id: 1, title: "Updated", isCompleted: true)
        let useCase = StubFetchItemsUseCase(result: .success([original]))
        let viewModel = ItemListViewModel(fetchItemsUseCase: useCase)
        await viewModel.loadItems()

        viewModel.updateItem(updated, for: 1)

        #expect(viewModel.item(withID: 1) == updated)
        #expect(useCase.updatedItems == [updated])
    }

    @Test func updateItemKeepsOriginalValueWhenPersistenceFails() async {
        let original = Item(id: 1, title: "Original", isCompleted: false)
        let updated = Item(id: 1, title: "Updated", isCompleted: true)
        let useCase = StubFetchItemsUseCase(result: .success([original]))
        let viewModel = ItemListViewModel(fetchItemsUseCase: useCase)
        await viewModel.loadItems()

        useCase.updateError = TestError.failed
        viewModel.updateItem(updated, for: 1)

        #expect(viewModel.item(withID: 1) == original)
        #expect(viewModel.errorMessage == "The request failed.")
    }

    @Test func updateItemDoesNotReplaceWhenIDDoesNotMatch() async {
        let original = Item(id: 1, title: "Original", isCompleted: false)
        let mismatched = Item(id: 2, title: "Other", isCompleted: true)
        let viewModel = ItemListViewModel(
            fetchItemsUseCase: StubFetchItemsUseCase(result: .success([original]))
        )
        await viewModel.loadItems()

        viewModel.updateItem(mismatched, for: 1)

        #expect(viewModel.items == [original])
    }

    @Test func updateItemDoesNothingForUnknownID() async {
        let original = Item(id: 1, title: "Original", isCompleted: false)
        let updated = Item(id: 2, title: "Updated", isCompleted: true)
        let viewModel = ItemListViewModel(
            fetchItemsUseCase: StubFetchItemsUseCase(result: .success([original]))
        )
        await viewModel.loadItems()

        viewModel.updateItem(updated, for: 999)

        #expect(viewModel.items == [original])
    }

    @Test func loadItemsShowsLoadingThenPopulatesItemsOnSuccess() async {
        let items = [
            Item(id: 1, title: "First", isCompleted: false),
            Item(id: 2, title: "Second", isCompleted: true)
        ]
        let useCase = StubFetchItemsUseCase(result: .success(items))
        useCase.pauseExecution = true
        let viewModel = ItemListViewModel(fetchItemsUseCase: useCase)

        let loadingTask = Task { await viewModel.loadItems() }
        while useCase.executeCallCount == 0 {
            await Task.yield()
        }

        #expect(viewModel.isLoading)
        useCase.resumePausedExecution()
        await loadingTask.value

        #expect(viewModel.items == items)
        #expect(viewModel.isLoading == false)
        #expect(viewModel.errorMessage == nil)
        #expect(useCase.executeCallCount == 1)
    }

    @Test func loadItemsClearsErrorAndPopulatesItemsOnSuccess() async {
        let firstItem = Item(id: 1, title: "First", isCompleted: false)
        let useCase = StubFetchItemsUseCase(result: .success([firstItem]))
        let viewModel = ItemListViewModel(fetchItemsUseCase: useCase)

        useCase.result = .failure(TestError.failed)
        await viewModel.loadItems()
        #expect(viewModel.errorMessage == "The request failed.")

        useCase.result = .success([firstItem])
        await viewModel.loadItems()

        #expect(viewModel.items == [firstItem])
        #expect(viewModel.errorMessage == nil)
        #expect(viewModel.isLoading == false)
        #expect(useCase.executeCallCount == 2)
    }

    @Test func loadItemsSetsErrorMessageAndStopsLoadingOnFailure() async {
        let useCase = StubFetchItemsUseCase(result: .failure(TestError.failed))
        let viewModel = ItemListViewModel(fetchItemsUseCase: useCase)

        await viewModel.loadItems()

        #expect(viewModel.items.isEmpty)
        #expect(viewModel.errorMessage == "The request failed.")
        #expect(viewModel.isLoading == false)
        #expect(useCase.executeCallCount == 1)
    }

    @Test func refreshItemsRetainsCachedItemsWhenRefreshFails() async {
        let cachedItem = Item(id: 1, title: "Cached", isCompleted: false)
        let useCase = StubFetchItemsUseCase(result: .success([cachedItem]))
        let viewModel = ItemListViewModel(fetchItemsUseCase: useCase)
        await viewModel.loadItems()
        useCase.refreshResult = .failure(TestError.failed)

        await viewModel.refreshItems()

        #expect(viewModel.items == [cachedItem])
        #expect(viewModel.errorMessage == "The request failed.")
        #expect(viewModel.isRefreshing == false)
        #expect(useCase.refreshCallCount == 1)
    }
}
