import Combine
import Foundation

final class RecipesViewModel: ObservableObject {
    @Published var searchText = ""
    @Published var activeFilter: RecipeFilterChip = .all
    @Published var sortOption: RecipeSortOption = .default
    @Published var showAddSheet = false
    @Published var editingRecipe: Recipe?
    @Published var showStarBurst = false
    @Published var showSuccessCheck = false
    @Published var selectedRecipe: Recipe?

    private var store: AppStorage?
    private var cancellables = Set<AnyCancellable>()

    func bind(store: AppStorage) {
        guard self.store == nil else { return }
        self.store = store
        store.$recipes
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
    }

    var filteredRecipes: [Recipe] {
        guard let store else { return [] }
        var list = store.recipes

        switch activeFilter {
        case .all:
            break
        case .quick:
            list = list.filter { $0.cookTimeMinutes < 30 }
        case .favorites:
            list = list.filter(\.isFavorite)
        case .breakfast:
            list = list.filter { $0.tags.contains(.breakfast) }
        case .vegan:
            list = list.filter { $0.tags.contains(.vegan) }
        case .glutenFree:
            list = list.filter { $0.tags.contains(.glutenFree) }
        case .weeknight:
            list = list.filter { $0.tags.contains(.weeknight) }
        }

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !query.isEmpty {
            list = list.filter {
                $0.title.lowercased().contains(query) ||
                $0.ingredients.joined(separator: " ").lowercased().contains(query) ||
                $0.tags.map(\.rawValue).joined(separator: " ").lowercased().contains(query) ||
                $0.notes.lowercased().contains(query)
            }
        }

        switch sortOption {
        case .default:
            break
        case .cookTimeAsc:
            list.sort { $0.cookTimeMinutes < $1.cookTimeMinutes }
        case .cookTimeDesc:
            list.sort { $0.cookTimeMinutes > $1.cookTimeMinutes }
        }

        return list
    }

    func saveRecipe(
        existingID: String?,
        title: String,
        ingredients: String,
        steps: String,
        cookTime: Int,
        tags: Set<RecipeTag>,
        notes: String,
        portions: Int
    ) -> String? {
        guard let store else { return nil }
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return "Title is required." }
        guard cookTime > 0 else { return "Cook time must be greater than zero." }
        guard portions > 0 else { return "Portions must be at least 1." }

        let ingredientList = ingredients
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        let stepList = steps
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        guard !ingredientList.isEmpty else { return "Add at least one ingredient." }
        guard !stepList.isEmpty else { return "Add at least one step." }

        if let existingID,
           let index = store.recipes.firstIndex(where: { $0.id == existingID }) {
            var recipe = store.recipes[index]
            recipe.title = trimmedTitle
            recipe.ingredients = ingredientList
            recipe.steps = stepList
            recipe.cookTimeMinutes = cookTime
            recipe.tags = Array(tags)
            recipe.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
            recipe.defaultPortions = portions
            store.recipes[index] = recipe
        } else {
            let recipe = Recipe(
                title: trimmedTitle,
                ingredients: ingredientList,
                steps: stepList,
                cookTimeMinutes: cookTime,
                tags: Array(tags),
                notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
                defaultPortions: portions
            )
            store.recipes.insert(recipe, at: 0)
        }

        store.recordMeaningfulActivity()
        FeedbackManager.success()
        showSuccessCheck = true
        return nil
    }

    func duplicateRecipe(_ recipe: Recipe) {
        store?.duplicateRecipe(recipe)
        FeedbackManager.success()
        showSuccessCheck = true
    }

    func addToGrocery(_ recipe: Recipe, portions: Int) {
        store?.addIngredientsToGrocery(from: recipe, portions: portions)
        FeedbackManager.success()
        showSuccessCheck = true
    }

    func toggleFavorite(_ recipe: Recipe) {
        guard let store else { return }
        let newValue = !recipe.isFavorite
        store.toggleFavorite(recipeID: recipe.id, isFavorite: newValue)
        if newValue {
            FeedbackManager.mediumImpact()
            FeedbackManager.favoriteSound()
            showStarBurst = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
                self?.showStarBurst = false
            }
        } else {
            FeedbackManager.lightTap()
        }
    }

    func openRecipe(_ recipe: Recipe) {
        selectedRecipe = recipe
        store?.markRecipeViewed(id: recipe.id)
    }

    func deleteRecipe(_ recipe: Recipe) {
        store?.recipes.removeAll { $0.id == recipe.id }
        FeedbackManager.lightTap()
    }

    func recipe(by id: String) -> Recipe? {
        store?.recipes.first { $0.id == id }
    }
}
