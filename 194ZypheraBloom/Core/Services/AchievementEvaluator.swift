import Foundation

struct AchievementEvaluator {
    static func newlyUnlocked(
        store: AppStorage,
        previouslyUnlocked: Set<String>
    ) -> [AchievementDefinition] {
        let current = Set(store.achievementsUnlocked.keys)
        let fresh = current.subtracting(previouslyUnlocked)
        return AchievementDefinition.all.filter { fresh.contains($0.id) }
    }

    static func evaluateAll(store: AppStorage) {
        let checks: [(String, Bool)] = [
            ("first_discovery", store.recipesViewed >= 1),
            ("recipe_enthusiast", store.recipesViewed >= 10),
            ("favourites_fanatic", store.favouritesAdded >= 5),
            ("meal_planner_pro", store.listsCompleted >= 3),
            ("timer_champ", store.timersFinished >= 5),
            ("culinary_explorer", store.recipesViewed >= 20),
            ("shopping_list_master", store.listsCompleted >= 10),
            ("top_chef", store.favouritesAdded >= 50)
        ]
        for (id, met) in checks where met {
            store.unlockAchievement(id: id)
        }
    }
}
