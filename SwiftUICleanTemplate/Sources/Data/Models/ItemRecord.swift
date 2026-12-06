import SwiftData

@Model
final class ItemRecord {
    @Attribute(.unique) var id: Int
    var title: String
    var isCompleted: Bool
    var isLocallyEdited: Bool

    init(id: Int, title: String, isCompleted: Bool, isLocallyEdited: Bool = false) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
        self.isLocallyEdited = isLocallyEdited
    }

    func toDomain() -> Item {
        Item(id: id, title: title, isCompleted: isCompleted)
    }
}
