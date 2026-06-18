import Foundation

struct IngredientSwapSuggestion: Identifiable, Hashable {
    let id = UUID()
    let original: String
    let swap: String
    let reason: String
}

enum IngredientSwapAdvisor {
    static func suggestions(for recipe: Recipe) -> [IngredientSwapSuggestion] {
        var results: [IngredientSwapSuggestion] = []

        for ingredient in recipe.ingredients {
            let lower = ingredient.lowercased()
            if let match = directMatches.first(where: { lower.contains($0.keyword) }) {
                results.append(
                    IngredientSwapSuggestion(
                        original: ingredient,
                        swap: match.swap,
                        reason: match.reason
                    )
                )
            }
        }

        if recipe.tags.contains(.vegan), results.count < 2 {
            results.append(
                IngredientSwapSuggestion(
                    original: "Dairy or egg-based add-ins",
                    swap: "Silken tofu, cashew cream, or aquafaba",
                    reason: "Keeps the dish fully plant-based without losing richness."
                )
            )
        }

        if recipe.tags.contains(.glutenFree), results.count < 2 {
            results.append(
                IngredientSwapSuggestion(
                    original: "Wheat noodles or flour",
                    swap: "Rice noodles, chickpea pasta, or almond flour",
                    reason: "Maintains texture while staying gluten-free."
                )
            )
        }

        if results.isEmpty {
            results.append(
                IngredientSwapSuggestion(
                    original: "Seasonal produce",
                    swap: "Swap in whatever crisp vegetables you have on hand",
                    reason: "Weeknight cooking works best when you adapt to your pantry."
                )
            )
        }

        return Array(results.prefix(4))
    }

    private static let directMatches: [(keyword: String, swap: String, reason: String)] = [
        ("milk", "Unsweetened oat or almond milk", "Same consistency with a lighter finish."),
        ("egg", "Flax egg (1 tbsp ground flax + 3 tbsp water)", "Binds bowls and bakes without eggs."),
        ("butter", "Olive oil or coconut oil", "Works for sautéing and roasting."),
        ("feta", "Crumbled tofu with lemon and salt", "Adds a tangy, salty bite."),
        ("quinoa", "Farro or brown rice", "Use whichever cooked grain you already have."),
        ("chickpea", "White beans or butter beans", "Similar protein and creamy texture."),
        ("tortilla", "Lettuce cups or warm pita", "Quick swap when you are out of wraps."),
        ("granola", "Toasted seeds and chopped nuts", "Keeps crunch without added sugar.")
    ]
}
