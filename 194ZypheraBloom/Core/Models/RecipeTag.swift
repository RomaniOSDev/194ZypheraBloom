import Foundation

enum RecipeTag: String, Codable, CaseIterable, Identifiable {
    case breakfast = "Breakfast"
    case vegan = "Vegan"
    case glutenFree = "Gluten-Free"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .breakfast: return "sunrise.fill"
        case .vegan: return "leaf.fill"
        case .glutenFree: return "checkmark.seal.fill"
        }
    }
}

enum RecipeSortOption: String, CaseIterable, Identifiable {
    case `default` = "Default"
    case cookTimeAsc = "Time: Short"
    case cookTimeDesc = "Time: Long"

    var id: String { rawValue }
}

enum RecipeFilterChip: String, CaseIterable, Identifiable {
    case all = "All"
    case quick = "Under 30 min"
    case favorites = "Favorites"
    case breakfast = "Breakfast"
    case vegan = "Vegan"
    case glutenFree = "Gluten-Free"

    var id: String { rawValue }
}
