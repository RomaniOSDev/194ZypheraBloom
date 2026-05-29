import Foundation

struct Recipe: Identifiable, Codable, Equatable, Hashable {
    let id: String
    var title: String
    var ingredients: [String]
    var steps: [String]
    var cookTimeMinutes: Int
    var isFavorite: Bool
    var tags: [RecipeTag]
    var notes: String
    var defaultPortions: Int

    init(
        id: String = UUID().uuidString,
        title: String,
        ingredients: [String],
        steps: [String],
        cookTimeMinutes: Int,
        isFavorite: Bool = false,
        tags: [RecipeTag] = [],
        notes: String = "",
        defaultPortions: Int = 4
    ) {
        self.id = id
        self.title = title
        self.ingredients = ingredients
        self.steps = steps
        self.cookTimeMinutes = cookTimeMinutes
        self.isFavorite = isFavorite
        self.tags = tags
        self.notes = notes
        self.defaultPortions = max(1, defaultPortions)
    }

    enum CodingKeys: String, CodingKey {
        case id, title, ingredients, steps, cookTimeMinutes, isFavorite, tags, notes, defaultPortions
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        ingredients = try container.decode([String].self, forKey: .ingredients)
        steps = try container.decode([String].self, forKey: .steps)
        cookTimeMinutes = try container.decode(Int.self, forKey: .cookTimeMinutes)
        isFavorite = try container.decodeIfPresent(Bool.self, forKey: .isFavorite) ?? false
        tags = try container.decodeIfPresent([RecipeTag].self, forKey: .tags) ?? []
        notes = try container.decodeIfPresent(String.self, forKey: .notes) ?? ""
        defaultPortions = max(1, try container.decodeIfPresent(Int.self, forKey: .defaultPortions) ?? 4)
    }
}
