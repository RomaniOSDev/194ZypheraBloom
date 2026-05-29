import Foundation

enum GroceryCategory: String, Codable, CaseIterable, Identifiable {
    case produce = "Produce"
    case dairy = "Dairy"
    case bakery = "Bakery"
    case meat = "Meat"
    case pantry = "Pantry"
    case frozen = "Frozen"
    case other = "Other"

    var id: String { rawValue }
}

struct GroceryItem: Identifiable, Codable, Equatable {
    let id: String
    var name: String
    var category: GroceryCategory
    var isCompleted: Bool
    var sortOrder: Int

    init(
        id: String = UUID().uuidString,
        name: String,
        category: GroceryCategory,
        isCompleted: Bool = false,
        sortOrder: Int = 0
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.isCompleted = isCompleted
        self.sortOrder = sortOrder
    }

    enum CodingKeys: String, CodingKey {
        case id, name, category, isCompleted, sortOrder
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        category = try container.decode(GroceryCategory.self, forKey: .category)
        isCompleted = try container.decodeIfPresent(Bool.self, forKey: .isCompleted) ?? false
        sortOrder = try container.decodeIfPresent(Int.self, forKey: .sortOrder) ?? 0
    }
}
