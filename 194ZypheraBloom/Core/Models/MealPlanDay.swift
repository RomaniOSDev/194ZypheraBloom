import Foundation

struct MealPlanDay: Identifiable, Codable, Equatable {
    let id: String
    var dayLabel: String
    var mealName: String
    var recipeID: String?

    init(
        id: String = UUID().uuidString,
        dayLabel: String,
        mealName: String = "",
        recipeID: String? = nil
    ) {
        self.id = id
        self.dayLabel = dayLabel
        self.mealName = mealName
        self.recipeID = recipeID
    }

    enum CodingKeys: String, CodingKey {
        case id, dayLabel, mealName, recipeID
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        dayLabel = try container.decode(String.self, forKey: .dayLabel)
        mealName = try container.decodeIfPresent(String.self, forKey: .mealName) ?? ""
        recipeID = try container.decodeIfPresent(String.self, forKey: .recipeID)
    }
}
