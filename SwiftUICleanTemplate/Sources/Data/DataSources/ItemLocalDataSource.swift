import Foundation
import SwiftData

@MainActor
final class ItemLocalDataSource {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchItems() throws -> [Item] {
        let descriptor = FetchDescriptor<ItemRecord>(sortBy: [SortDescriptor(\.id)])
        return try modelContext.fetch(descriptor).map { $0.toDomain() }
    }

    func upsertRemoteItems(_ items: [Item]) throws {
        let descriptor = FetchDescriptor<ItemRecord>()
        let records = try modelContext.fetch(descriptor)
        var recordsByID = Dictionary(uniqueKeysWithValues: records.map { ($0.id, $0) })

        for item in items {
            if let record = recordsByID[item.id] {
                guard !record.isLocallyEdited else { continue }
                record.title = item.title
                record.isCompleted = item.isCompleted
            } else {
                let record = ItemRecord(
                    id: item.id,
                    title: item.title,
                    isCompleted: item.isCompleted
                )
                modelContext.insert(record)
                recordsByID[item.id] = record
            }
        }

        try modelContext.save()
    }

    func updateItem(_ item: Item) throws {
        let itemID = item.id
        var descriptor = FetchDescriptor<ItemRecord>(
            predicate: #Predicate { $0.id == itemID }
        )
        descriptor.fetchLimit = 1

        if let record = try modelContext.fetch(descriptor).first {
            record.title = item.title
            record.isCompleted = item.isCompleted
            record.isLocallyEdited = true
        } else {
            modelContext.insert(
                ItemRecord(
                    id: item.id,
                    title: item.title,
                    isCompleted: item.isCompleted,
                    isLocallyEdited: true
                )
            )
        }

        try modelContext.save()
    }
}
