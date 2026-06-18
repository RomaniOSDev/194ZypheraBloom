import Foundation

struct StarterRecipeCatalog {
    static let weeknightPicks: [Recipe] = [
        Recipe(
            id: "starter-citrus-greens-bowl",
            title: "Citrus Greens Power Bowl",
            ingredients: [
                "2 cups baby kale",
                "1 cup cooked quinoa",
                "1 orange, segmented",
                "1/2 avocado, sliced",
                "1/4 cup toasted pumpkin seeds",
                "2 tbsp olive oil",
                "1 tbsp lemon juice",
                "Salt and pepper"
            ],
            steps: [
                "Warm quinoa and spread it in a wide bowl.",
                "Toss kale with olive oil, lemon juice, salt, and pepper.",
                "Layer greens, quinoa, orange segments, and avocado.",
                "Finish with pumpkin seeds and an extra drizzle of citrus."
            ],
            cookTimeMinutes: 18,
            tags: [.vegan, .glutenFree, .weeknight],
            notes: "Best served immediately while the greens stay crisp.",
            defaultPortions: 2
        ),
        Recipe(
            id: "starter-smoky-chickpea-tacos",
            title: "Smoky Chickpea Tacos",
            ingredients: [
                "2 cans chickpeas, drained",
                "1 tsp smoked paprika",
                "1/2 tsp cumin",
                "8 small corn tortillas",
                "1 cup shredded cabbage",
                "1/2 cup salsa verde",
                "Lime wedges"
            ],
            steps: [
                "Warm chickpeas in a pan with paprika, cumin, and a splash of water.",
                "Mash half the chickpeas for texture and season to taste.",
                "Char tortillas in a dry pan for 20 seconds per side.",
                "Fill tortillas with chickpeas, cabbage, salsa, and lime."
            ],
            cookTimeMinutes: 22,
            tags: [.vegan, .weeknight],
            notes: "Add pickled onions for extra brightness.",
            defaultPortions: 4
        ),
        Recipe(
            id: "starter-ginger-miso-noodles",
            title: "Ginger Miso Noodle Bowl",
            ingredients: [
                "8 oz rice noodles",
                "2 tbsp white miso",
                "1 tbsp grated ginger",
                "2 cups baby bok choy",
                "1 cup edamame",
                "2 green onions, sliced",
                "1 tbsp sesame oil"
            ],
            steps: [
                "Cook noodles until tender, then drain and rinse.",
                "Whisk miso, ginger, and 1/2 cup warm water into a sauce.",
                "Sauté bok choy until wilted, then add edamame.",
                "Toss noodles with sauce, vegetables, sesame oil, and green onions."
            ],
            cookTimeMinutes: 20,
            tags: [.vegan, .weeknight],
            notes: "Use tamari if you want a deeper savory finish.",
            defaultPortions: 3
        ),
        Recipe(
            id: "starter-herb-frittata-bites",
            title: "Herb Frittata Bites",
            ingredients: [
                "6 eggs",
                "1/4 cup milk",
                "1/2 cup spinach, chopped",
                "1/4 cup feta, crumbled",
                "2 tbsp fresh dill",
                "Salt and pepper"
            ],
            steps: [
                "Preheat oven to 375°F and grease a muffin tin.",
                "Whisk eggs, milk, salt, and pepper until smooth.",
                "Fold in spinach, feta, and dill.",
                "Bake 14 minutes until set and lightly golden."
            ],
            cookTimeMinutes: 25,
            tags: [.breakfast, .weeknight, .glutenFree],
            notes: "Keeps well in the fridge for two mornings.",
            defaultPortions: 6
        ),
        Recipe(
            id: "starter-roasted-tray-lentils",
            title: "Roasted Tray Lentils",
            ingredients: [
                "1 1/2 cups cooked lentils",
                "2 carrots, chunked",
                "1 red bell pepper, sliced",
                "2 tbsp olive oil",
                "1 tsp dried thyme",
                "1 tbsp balsamic vinegar"
            ],
            steps: [
                "Heat oven to 425°F and line a sheet pan.",
                "Toss vegetables with olive oil, thyme, salt, and pepper.",
                "Roast 18 minutes, then add lentils to the tray.",
                "Roast 8 more minutes and finish with balsamic vinegar."
            ],
            cookTimeMinutes: 30,
            tags: [.vegan, .glutenFree, .weeknight],
            notes: "Serve over warm grains or tucked into lettuce cups.",
            defaultPortions: 4
        ),
        Recipe(
            id: "starter-berry-chia-parfait",
            title: "Berry Chia Parfait",
            ingredients: [
                "3 tbsp chia seeds",
                "1 cup almond milk",
                "1 tbsp maple syrup",
                "1/2 cup mixed berries",
                "1/4 cup granola",
                "Mint leaves"
            ],
            steps: [
                "Stir chia seeds, almond milk, and maple syrup in a jar.",
                "Refrigerate at least 20 minutes until thickened.",
                "Layer chia pudding with berries and granola.",
                "Top with mint and serve chilled."
            ],
            cookTimeMinutes: 12,
            tags: [.breakfast, .vegan, .glutenFree, .weeknight],
            notes: "Prepare the chia base the night before for faster mornings.",
            defaultPortions: 2
        )
    ]

    static func recipe(withID id: String) -> Recipe? {
        weeknightPicks.first { $0.id == id }
    }
}
