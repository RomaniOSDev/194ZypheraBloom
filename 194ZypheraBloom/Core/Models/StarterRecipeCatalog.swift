import Foundation

struct StarterRecipeCatalog {
    static let weeknightPicks: [Recipe] = [
        Recipe(
            id: "starter-citrus-greens-bowl",
            title: "Citrus Greens Power Bowl",
            ingredients: ["2 cups baby kale", "1 cup cooked quinoa", "1 orange, segmented", "1/2 avocado, sliced", "1/4 cup toasted pumpkin seeds", "2 tbsp olive oil", "1 tbsp lemon juice", "Salt and pepper"],
            steps: ["Warm quinoa and spread it in a wide bowl.", "Toss kale with olive oil, lemon juice, salt, and pepper.", "Layer greens, quinoa, orange segments, and avocado.", "Finish with pumpkin seeds and an extra drizzle of citrus."],
            cookTimeMinutes: 18,
            tags: [.vegan, .glutenFree, .weeknight],
            notes: "Best served immediately while the greens stay crisp.",
            defaultPortions: 2
        ),
        Recipe(
            id: "starter-smoky-chickpea-tacos",
            title: "Smoky Chickpea Tacos",
            ingredients: ["2 cans chickpeas, drained", "1 tsp smoked paprika", "1/2 tsp cumin", "8 small corn tortillas", "1 cup shredded cabbage", "1/2 cup salsa verde", "Lime wedges"],
            steps: ["Warm chickpeas in a pan with paprika, cumin, and a splash of water.", "Mash half the chickpeas for texture and season to taste.", "Char tortillas in a dry pan for 20 seconds per side.", "Fill tortillas with chickpeas, cabbage, salsa, and lime."],
            cookTimeMinutes: 22,
            tags: [.vegan, .weeknight],
            notes: "Add pickled onions for extra brightness.",
            defaultPortions: 4
        ),
        Recipe(
            id: "starter-ginger-miso-noodles",
            title: "Ginger Miso Noodle Bowl",
            ingredients: ["8 oz rice noodles", "2 tbsp white miso", "1 tbsp grated ginger", "2 cups baby bok choy", "1 cup edamame", "2 green onions, sliced", "1 tbsp sesame oil"],
            steps: ["Cook noodles until tender, then drain and rinse.", "Whisk miso, ginger, and 1/2 cup warm water into a sauce.", "Sauté bok choy until wilted, then add edamame.", "Toss noodles with sauce, vegetables, sesame oil, and green onions."],
            cookTimeMinutes: 20,
            tags: [.vegan, .weeknight],
            notes: "Use tamari if you want a deeper savory finish.",
            defaultPortions: 3
        ),
        Recipe(
            id: "starter-herb-frittata-bites",
            title: "Herb Frittata Bites",
            ingredients: ["6 eggs", "1/4 cup milk", "1/2 cup spinach, chopped", "1/4 cup feta, crumbled", "2 tbsp fresh dill", "Salt and pepper"],
            steps: ["Preheat oven to 375°F and grease a muffin tin.", "Whisk eggs, milk, salt, and pepper until smooth.", "Fold in spinach, feta, and dill.", "Bake 14 minutes until set and lightly golden."],
            cookTimeMinutes: 25,
            tags: [.breakfast, .weeknight, .glutenFree],
            notes: "Keeps well in the fridge for two mornings.",
            defaultPortions: 6
        ),
        Recipe(
            id: "starter-roasted-tray-lentils",
            title: "Roasted Tray Lentils",
            ingredients: ["1 1/2 cups cooked lentils", "2 carrots, chunked", "1 red bell pepper, sliced", "2 tbsp olive oil", "1 tsp dried thyme", "1 tbsp balsamic vinegar"],
            steps: ["Heat oven to 425°F and line a sheet pan.", "Toss vegetables with olive oil, thyme, salt, and pepper.", "Roast 18 minutes, then add lentils to the tray.", "Roast 8 more minutes and finish with balsamic vinegar."],
            cookTimeMinutes: 30,
            tags: [.vegan, .glutenFree, .weeknight],
            notes: "Serve over warm grains or tucked into lettuce cups.",
            defaultPortions: 4
        ),
        Recipe(
            id: "starter-berry-chia-parfait",
            title: "Berry Chia Parfait",
            ingredients: ["3 tbsp chia seeds", "1 cup almond milk", "1 tbsp maple syrup", "1/2 cup mixed berries", "1/4 cup granola", "Mint leaves"],
            steps: ["Stir chia seeds, almond milk, and maple syrup in a jar.", "Refrigerate at least 20 minutes until thickened.", "Layer chia pudding with berries and granola.", "Top with mint and serve chilled."],
            cookTimeMinutes: 12,
            tags: [.breakfast, .vegan, .glutenFree, .weeknight],
            notes: "Prepare the chia base the night before for faster mornings.",
            defaultPortions: 2
        ),
        Recipe(
            id: "starter-lemon-garlic-shrimp-skillet",
            title: "Lemon Garlic Shrimp Skillet",
            ingredients: ["1 lb shrimp, peeled", "3 garlic cloves, minced", "2 tbsp olive oil", "1 lemon, zested and juiced", "2 cups baby spinach", "Parsley"],
            steps: ["Pat shrimp dry and season with salt and pepper.", "Sauté garlic in olive oil for 30 seconds.", "Add shrimp and cook 2 minutes per side.", "Toss with lemon, spinach, and parsley until wilted."],
            cookTimeMinutes: 15,
            tags: [.glutenFree, .weeknight],
            notes: "Serve over rice or with warm flatbread.",
            defaultPortions: 3
        ),
        Recipe(
            id: "starter-tomato-basil-orzo",
            title: "Tomato Basil Orzo",
            ingredients: ["1 cup orzo", "1 can crushed tomatoes", "2 cups vegetable broth", "1/2 cup fresh basil", "2 tbsp olive oil", "Parmesan"],
            steps: ["Toast orzo in olive oil for 2 minutes.", "Add tomatoes and broth, simmer until creamy.", "Stir in basil and a pinch of salt.", "Finish with grated parmesan."],
            cookTimeMinutes: 20,
            tags: [.weeknight],
            notes: "Use nutritional yeast for a dairy-free finish.",
            defaultPortions: 4
        ),
        Recipe(
            id: "starter-crispy-tofu-lettuce-cups",
            title: "Crispy Tofu Lettuce Cups",
            ingredients: ["14 oz firm tofu", "2 tbsp soy sauce", "1 tbsp cornstarch", "1 tbsp sesame oil", "Butter lettuce leaves", "1 carrot, shredded", "Chili flakes"],
            steps: ["Press tofu, cube, and toss with soy sauce and cornstarch.", "Pan-fry in sesame oil until crisp.", "Spoon into lettuce leaves with carrot.", "Finish with chili flakes."],
            cookTimeMinutes: 18,
            tags: [.vegan, .weeknight],
            notes: "Great with a quick peanut drizzle.",
            defaultPortions: 3
        ),
        Recipe(
            id: "starter-pesto-white-bean-toast",
            title: "Pesto White Bean Toast",
            ingredients: ["4 thick bread slices", "1 can white beans", "3 tbsp pesto", "1 cup arugula", "Lemon wedges", "Olive oil"],
            steps: ["Toast bread until golden.", "Mash beans with pesto and a splash of olive oil.", "Spread on toast and top with arugula.", "Squeeze lemon over each slice."],
            cookTimeMinutes: 12,
            tags: [.vegan, .weeknight],
            notes: "Use gluten-free bread if needed.",
            defaultPortions: 2
        ),
        Recipe(
            id: "starter-sesame-cucumber-soba",
            title: "Sesame Cucumber Soba",
            ingredients: ["8 oz soba noodles", "1 cucumber, thinly sliced", "2 tbsp sesame oil", "1 tbsp rice vinegar", "1 tbsp soy sauce", "Sesame seeds"],
            steps: ["Cook soba, rinse under cold water, and drain.", "Toss with sesame oil, vinegar, and soy sauce.", "Fold in cucumber slices.", "Top with sesame seeds."],
            cookTimeMinutes: 16,
            tags: [.vegan, .weeknight],
            notes: "Chill 10 minutes for a colder bowl.",
            defaultPortions: 3
        ),
        Recipe(
            id: "starter-turkey-zucchini-skillet",
            title: "Turkey Zucchini Skillet",
            ingredients: ["1 lb ground turkey", "2 zucchini, diced", "1 tsp oregano", "1 cup marinara", "2 garlic cloves", "Olive oil"],
            steps: ["Brown turkey with garlic in olive oil.", "Add zucchini and oregano, cook 5 minutes.", "Stir in marinara and simmer briefly.", "Season and serve hot."],
            cookTimeMinutes: 20,
            tags: [.glutenFree, .weeknight],
            notes: "Works over cauliflower rice.",
            defaultPortions: 4
        ),
        Recipe(
            id: "starter-coconut-curry-chickpeas",
            title: "Coconut Curry Chickpeas",
            ingredients: ["2 cans chickpeas", "1 can coconut milk", "2 tbsp red curry paste", "2 cups spinach", "1 lime", "Jasmine rice"],
            steps: ["Warm curry paste in a pot until fragrant.", "Add coconut milk and chickpeas, simmer 8 minutes.", "Fold in spinach until wilted.", "Finish with lime and serve over rice."],
            cookTimeMinutes: 18,
            tags: [.vegan, .glutenFree, .weeknight],
            notes: "Use leftover rice to stay under 20 minutes.",
            defaultPortions: 4
        ),
        Recipe(
            id: "starter-honey-mustard-salmon",
            title: "Honey Mustard Salmon",
            ingredients: ["4 salmon fillets", "2 tbsp Dijon mustard", "1 tbsp honey", "1 tbsp olive oil", "Asparagus spears", "Lemon"],
            steps: ["Mix mustard, honey, and olive oil.", "Brush salmon and roast with asparagus at 425°F.", "Cook 12–14 minutes until flaky.", "Serve with lemon wedges."],
            cookTimeMinutes: 20,
            tags: [.glutenFree, .weeknight],
            notes: "Swap asparagus for green beans.",
            defaultPortions: 4
        ),
        Recipe(
            id: "starter-avocado-egg-rice",
            title: "Avocado Egg Rice Bowl",
            ingredients: ["2 cups cooked rice", "2 eggs", "1 avocado", "1 tbsp soy sauce", "Chili oil", "Green onions"],
            steps: ["Warm rice in bowls.", "Fry eggs sunny-side up.", "Top rice with avocado and eggs.", "Drizzle soy sauce and chili oil, finish with green onions."],
            cookTimeMinutes: 12,
            tags: [.weeknight, .glutenFree],
            notes: "Use leftover rice for the fastest plate.",
            defaultPortions: 2
        ),
        Recipe(
            id: "starter-mushroom-farro-pan",
            title: "Mushroom Farro Pan",
            ingredients: ["2 cups cooked farro", "12 oz mushrooms", "2 tbsp butter", "1 shallot", "Thyme", "Parmesan"],
            steps: ["Sauté shallot and mushrooms in butter.", "Add thyme and cooked farro.", "Toss until hot and glossy.", "Finish with parmesan."],
            cookTimeMinutes: 18,
            tags: [.weeknight],
            notes: "Olive oil keeps it dairy-light.",
            defaultPortions: 3
        ),
        Recipe(
            id: "starter-black-bean-quesadillas",
            title: "Black Bean Quesadillas",
            ingredients: ["4 flour tortillas", "1 can black beans", "1 cup shredded cheese", "1 tsp cumin", "Salsa", "Greek yogurt"],
            steps: ["Mash beans with cumin.", "Fill tortillas with beans and cheese.", "Toast in a dry pan until crisp.", "Serve with salsa and yogurt."],
            cookTimeMinutes: 15,
            tags: [.weeknight],
            notes: "Corn tortillas work for a lighter version.",
            defaultPortions: 4
        ),
        Recipe(
            id: "starter-thai-peanut-slaw-wraps",
            title: "Thai Peanut Slaw Wraps",
            ingredients: ["3 cups coleslaw mix", "1/4 cup peanut butter", "1 tbsp lime juice", "1 tbsp soy sauce", "4 large tortillas", "Cilantro"],
            steps: ["Whisk peanut butter, lime, and soy sauce.", "Toss with coleslaw mix and cilantro.", "Fill tortillas and roll tightly.", "Slice in half and serve."],
            cookTimeMinutes: 12,
            tags: [.vegan, .weeknight],
            notes: "Add shredded chicken if you want more protein.",
            defaultPortions: 4
        ),
        Recipe(
            id: "starter-garlicky-broccoli-pasta",
            title: "Garlicky Broccoli Pasta",
            ingredients: ["12 oz pasta", "4 cups broccoli florets", "4 garlic cloves", "1/4 cup olive oil", "Chili flakes", "Lemon zest"],
            steps: ["Boil pasta and add broccoli for the last 3 minutes.", "Warm garlic and chili in olive oil.", "Toss drained pasta and broccoli in the oil.", "Finish with lemon zest and salt."],
            cookTimeMinutes: 20,
            tags: [.vegan, .weeknight],
            notes: "Save a splash of pasta water for silkiness.",
            defaultPortions: 4
        ),
        Recipe(
            id: "starter-chipotle-sweet-potato-hash",
            title: "Chipotle Sweet Potato Hash",
            ingredients: ["2 sweet potatoes, diced", "1 red onion", "1 bell pepper", "1 tsp chipotle powder", "2 tbsp olive oil", "Eggs optional"],
            steps: ["Sauté sweet potatoes in oil until tender.", "Add onion, pepper, and chipotle powder.", "Cook until edges brown.", "Top with a fried egg if desired."],
            cookTimeMinutes: 22,
            tags: [.vegan, .glutenFree, .weeknight, .breakfast],
            notes: "Microwave potatoes 4 minutes first to speed things up.",
            defaultPortions: 3
        ),
        Recipe(
            id: "starter-tuna-white-bean-salad",
            title: "Tuna White Bean Salad",
            ingredients: ["2 cans tuna", "1 can white beans", "1 celery stalk", "2 tbsp olive oil", "1 tbsp lemon juice", "Parsley"],
            steps: ["Drain tuna and beans.", "Chop celery and parsley.", "Toss everything with olive oil and lemon.", "Season and serve chilled or room temperature."],
            cookTimeMinutes: 10,
            tags: [.glutenFree, .weeknight],
            notes: "Excellent stuffed into pita or over greens.",
            defaultPortions: 3
        ),
        Recipe(
            id: "starter-green-goddess-chicken",
            title: "Green Goddess Chicken",
            ingredients: ["1 lb chicken tenders", "1/2 cup yogurt", "1 cup herbs (parsley, dill, chives)", "1 garlic clove", "1 tbsp lemon juice", "Olive oil"],
            steps: ["Blend yogurt, herbs, garlic, and lemon into a sauce.", "Sear chicken tenders in olive oil until cooked through.", "Spoon sauce over chicken.", "Serve with a quick salad."],
            cookTimeMinutes: 18,
            tags: [.glutenFree, .weeknight],
            notes: "Sauce doubles as a dip for cucumbers.",
            defaultPortions: 4
        ),
        Recipe(
            id: "starter-kimchi-fried-rice",
            title: "Kimchi Fried Rice",
            ingredients: ["3 cups cold rice", "1 cup kimchi, chopped", "2 eggs", "2 green onions", "1 tbsp gochujang", "Sesame oil"],
            steps: ["Scramble eggs and set aside.", "Stir-fry kimchi, then add rice and gochujang.", "Fold eggs back in with sesame oil.", "Finish with green onions."],
            cookTimeMinutes: 15,
            tags: [.weeknight],
            notes: "Cold leftover rice fries best.",
            defaultPortions: 3
        ),
        Recipe(
            id: "starter-caprese-chickpea-smash",
            title: "Caprese Chickpea Smash",
            ingredients: ["1 can chickpeas", "1 cup cherry tomatoes", "4 oz mozzarella pearls", "Fresh basil", "Balsamic glaze", "Olive oil"],
            steps: ["Lightly smash chickpeas with olive oil and salt.", "Fold in tomatoes, mozzarella, and basil.", "Drizzle balsamic glaze.", "Serve with toasted bread or alone."],
            cookTimeMinutes: 10,
            tags: [.glutenFree, .weeknight],
            notes: "Skip mozzarella for a vegan plate.",
            defaultPortions: 2
        )
    ]

    static func recipe(withID id: String) -> Recipe? {
        weeknightPicks.first { $0.id == id }
    }
}
