import Foundation

struct CookingLogEntry: Identifiable, Codable, Equatable {
    let id: String
    let recipeID: String
    let recipeTitle: String
    let cookedAt: Date

    init(
        id: String = UUID().uuidString,
        recipeID: String,
        recipeTitle: String,
        cookedAt: Date = Date()
    ) {
        self.id = id
        self.recipeID = recipeID
        self.recipeTitle = recipeTitle
        self.cookedAt = cookedAt
    }
}
