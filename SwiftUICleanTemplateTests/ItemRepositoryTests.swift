//
//  ItemRepositoryTests.swift
//  SwiftUICleanTemplateTests
//

import Testing
import SwiftData
@testable import SwiftUICleanTemplate

@MainActor
struct ItemRepositoryTests {
    @Test func fetchItemsReadsPersistedItemsWithoutRequestingTheAPI() async throws {
        let apiClient = StubAPIClient(result: [
            ItemDTO(id: 1, title: "First", completed: false),
            ItemDTO(id: 2, title: "Second", completed: true)
        ])
        let modelContainer = try makeModelContainer()
        modelContainer.mainContext.insert(ItemRecord(id: 1, title: "First", isCompleted: false))
        modelContainer.mainContext.insert(ItemRecord(id: 2, title: "Second", isCompleted: true))
        let repository = makeRepository(modelContainer: modelContainer, apiClient: apiClient)

        let items = try await repository.fetchItems()

        #expect(items == [
            Item(id: 1, title: "First", isCompleted: false),
            Item(id: 2, title: "Second", isCompleted: true)
        ])
        #expect(apiClient.requestedEndpoints.isEmpty)
    }

    @Test func refreshItemsRequestsTodosAndPersistsMappedDTOs() async throws {
        let apiClient = StubAPIClient(result: [
            ItemDTO(id: 1, title: "First", completed: false),
            ItemDTO(id: 2, title: "Second", completed: true)
        ])
        let modelContainer = try makeModelContainer()
        let repository = makeRepository(modelContainer: modelContainer, apiClient: apiClient)

        let items = try await repository.refreshItems()

        #expect(apiClient.requestedEndpoints == ["/todos"])
        #expect(items == [
            Item(id: 1, title: "First", isCompleted: false),
            Item(id: 2, title: "Second", isCompleted: true)
        ])
        #expect(try await repository.fetchItems() == items)
    }

    @Test func refreshItemsUpdatesRemoteRecordsButKeepsLocallyEditedItems() async throws {
        let apiClient = StubAPIClient(result: [
            ItemDTO(id: 1, title: "Remote title", completed: true),
            ItemDTO(id: 2, title: "Remote second", completed: true)
        ])
        let modelContainer = try makeModelContainer()
        modelContainer.mainContext.insert(
            ItemRecord(id: 1, title: "Local title", isCompleted: false, isLocallyEdited: true)
        )
        modelContainer.mainContext.insert(ItemRecord(id: 2, title: "Second", isCompleted: false))
        let repository = makeRepository(modelContainer: modelContainer, apiClient: apiClient)

        let items = try await repository.refreshItems()

        #expect(items == [
            Item(id: 1, title: "Local title", isCompleted: false),
            Item(id: 2, title: "Remote second", isCompleted: true)
        ])
    }

    @Test func refreshItemsPreservesCachedItemsWhenTheAPIRequestFails() async throws {
        let apiClient = StubAPIClient()
        apiClient.error = TestError.failed
        let modelContainer = try makeModelContainer()
        modelContainer.mainContext.insert(ItemRecord(id: 1, title: "Cached", isCompleted: false))
        let repository = makeRepository(modelContainer: modelContainer, apiClient: apiClient)

        do {
            _ = try await repository.refreshItems()
            Issue.record("Expected refreshItems() to throw")
        } catch {
            #expect(error is TestError)
        }

        #expect(try await repository.fetchItems() == [
            Item(id: 1, title: "Cached", isCompleted: false)
        ])
        #expect(apiClient.requestedEndpoints == ["/todos"])
    }

    @Test func updateItemPersistsLocalEdits() async throws {
        let modelContainer = try makeModelContainer()
        modelContainer.mainContext.insert(ItemRecord(id: 1, title: "Original", isCompleted: false))
        let repository = makeRepository(
            modelContainer: modelContainer,
            apiClient: StubAPIClient(result: [ItemDTO]())
        )

        try repository.updateItem(Item(id: 1, title: "Updated", isCompleted: true))

        #expect(try await repository.fetchItems() == [
            Item(id: 1, title: "Updated", isCompleted: true)
        ])
        let descriptor = FetchDescriptor<ItemRecord>()
        #expect(try modelContainer.mainContext.fetch(descriptor).first?.isLocallyEdited == true)
    }

    private func makeModelContainer() throws -> ModelContainer {
        let schema = Schema([ItemRecord.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return try ModelContainer(for: schema, configurations: [configuration])
    }

    private func makeRepository(
        modelContainer: ModelContainer,
        apiClient: APIClientProtocol
    ) -> ItemRepository {
        let localDataSource = ItemLocalDataSource(modelContext: modelContainer.mainContext)
        let remoteDataSource = ItemRemoteDataSource(apiClient: apiClient)
        return ItemRepository(
            localDataSource: localDataSource,
            remoteDataSource: remoteDataSource
        )
    }
}
